package coredns

import (
	"context"
	"fmt"
	"strings"

	"github.com/canonical/k8s/pkg/client/helm"
	"github.com/canonical/k8s/pkg/client/kubernetes"
	"github.com/canonical/k8s/pkg/k8sd/types"
	"github.com/canonical/k8s/pkg/log"
	"github.com/canonical/k8s/pkg/snap"
	"github.com/canonical/k8s/pkg/utils"
	corev1 "k8s.io/api/core/v1"
	apierrors "k8s.io/apimachinery/pkg/api/errors"
)

const (
	enabledMsgTmpl      = "enabled at %s"
	disabledMsg         = "disabled"
	deleteFailedMsgTmpl = "Failed to delete DNS, the error was: %v"
	deployFailedMsgTmpl = "Failed to deploy DNS, the error was: %v"

	// DeploymentName is the name of the CoreDNS deployment.
	DeploymentName = "coredns"
)

// Tolerations allow CoreDNS to be scheduled on control-plane nodes.
// Callers must not modify this shared scheduling configuration.
var Tolerations = []corev1.Toleration{
	{
		Key:      "node-role.kubernetes.io/control-plane",
		Operator: corev1.TolerationOpExists,
		Effect:   corev1.TaintEffectNoSchedule,
	},
}

// ApplyDNS manages the deployment of CoreDNS, with customization options from dns and kubelet, which are retrieved from the cluster configuration.
// ApplyDNS will uninstall CoreDNS from the cluster if dns.Enabled is false.
// ApplyDNS will install or refresh CoreDNS if dns.Enabled is true.
// ApplyDNS will return the ClusterIP address of the coredns service, if successful.
// ApplyDNS will let Kubernetes allocate a new ClusterIP if the stored one was taken by another Service,
// unless the user chose the stored one (dns.ServiceIPPinned), in which case it returns an error.
// ApplyDNS will always return a FeatureStatus indicating the current status of the
// deployment.
// ApplyDNS returns an error if anything fails. The error is also wrapped in the .Message field of the
// returned FeatureStatus.
func ApplyDNS(ctx context.Context, snap snap.Snap, dns types.DNS, kubelet types.Kubelet, _ types.Annotations) (types.FeatureStatus, string, error) {
	m := snap.HelmClient()

	if !dns.GetEnabled() {
		if _, err := m.Apply(ctx, Chart, helm.StateDeleted, nil); err != nil {
			err = fmt.Errorf("failed to uninstall coredns: %w", err)
			return types.FeatureStatus{
				Enabled: false,
				Version: ImageTag,
				Message: fmt.Sprintf(deleteFailedMsgTmpl, err),
			}, "", err
		}
		return types.FeatureStatus{
			Enabled: false,
			Version: ImageTag,
			Message: disabledMsg,
		}, "", nil
	}

	client, err := snap.KubernetesClient("")
	if err != nil {
		err = fmt.Errorf("failed to create kubernetes client: %w", err)
		return types.FeatureStatus{
			Enabled: false,
			Version: ImageTag,
			Message: fmt.Sprintf(deployFailedMsgTmpl, err),
		}, "", err
	}

	clusterIP, err := serviceIP(ctx, client, dns, kubelet)
	if err != nil {
		return types.FeatureStatus{
			Enabled: false,
			Version: ImageTag,
			Message: fmt.Sprintf(deployFailedMsgTmpl, err),
		}, "", err
	}

	serviceValues := map[string]any{
		"name":      "coredns",
		"clusterIP": clusterIP,
	}
	if err := keepDeployedDynamicClusterIP(ctx, snap, m, clusterIP, serviceValues); err != nil {
		return types.FeatureStatus{
			Enabled: false,
			Version: ImageTag,
			Message: fmt.Sprintf(deployFailedMsgTmpl, err),
		}, "", err
	}

	values := map[string]any{
		"image": map[string]any{
			"repository": imageRepo,
			"tag":        ImageTag,
		},
		"service": serviceValues,
		"serviceAccount": map[string]any{
			"create": true,
			"name":   "coredns",
		},
		"priorityClassName": "system-node-critical",
		"tolerations":       Tolerations,
		"deployment": map[string]any{
			"name": DeploymentName,
		},
		"rollingUpdate": map[string]any{
			"maxSurge":       1,
			"maxUnavailable": 0,
		},
		"servers": []map[string]any{
			{
				"zones": []map[string]any{
					{"zone": "."},
				},
				"port": 53,
				"plugins": []map[string]any{
					{"name": "errors"},
					{"name": "health", "configBlock": "lameduck 5s"},
					{"name": "ready"},
					{
						"name":        "kubernetes",
						"parameters":  fmt.Sprintf("%s in-addr.arpa ip6.arpa", kubelet.GetClusterDomain()),
						"configBlock": "pods insecure\nfallthrough in-addr.arpa ip6.arpa\nttl 30",
					},
					{"name": "prometheus", "parameters": "0.0.0.0:9153"},
					{"name": "forward", "parameters": fmt.Sprintf(". %s", strings.Join(dns.GetUpstreamNameservers(), " "))},
					{"name": "cache", "parameters": "30"},
					{"name": "loop"},
					{"name": "reload"},
					{"name": "loadbalance"},
				},
			},
		},
		// PodAntiAffinity: Preferably schedule CoreDNS pods on separate nodes.
		"affinity": map[string]any{
			"podAntiAffinity": map[string]any{
				"preferredDuringSchedulingIgnoredDuringExecution": []map[string]any{
					{
						"weight": 100,
						"podAffinityTerm": map[string]any{
							"labelSelector": map[string]any{
								"matchLabels": map[string]any{
									"app.kubernetes.io/name":     "coredns",
									"app.kubernetes.io/instance": Chart.Name,
									"k8s-app":                    "coredns",
								},
							},
							"topologyKey":    "kubernetes.io/hostname",
							"matchLabelKeys": []string{"pod-template-hash"},
						},
					},
				},
			},
		},
		// TopologySpreadConstraints: Evenly distribute CoreDNS pods across zones and nodes.
		"topologySpreadConstraints": []map[string]any{
			{
				"maxSkew":           1,
				"topologyKey":       "topology.kubernetes.io/zone",
				"whenUnsatisfiable": "ScheduleAnyway",
				"labelSelector": map[string]any{
					"matchLabels": map[string]any{
						"app.kubernetes.io/name":     "coredns",
						"app.kubernetes.io/instance": Chart.Name,
						"k8s-app":                    "coredns",
					},
				},
				"matchLabelKeys": []string{"pod-template-hash"},
			},
			{
				"maxSkew":           1,
				"topologyKey":       "kubernetes.io/hostname",
				"whenUnsatisfiable": "ScheduleAnyway",
				"labelSelector": map[string]any{
					"matchLabels": map[string]any{
						"app.kubernetes.io/name":     "coredns",
						"app.kubernetes.io/instance": Chart.Name,
						"k8s-app":                    "coredns",
					},
				},
				"matchLabelKeys": []string{"pod-template-hash"},
			},
		},
		// PDB: Ensure availability of CoreDNS during maintenance.
		"podDisruptionBudget": map[string]any{
			"minAvailable": 1,
		},
		// HPA: Scale pods based on CPU+memory utilization.
		"hpa": map[string]any{
			"enabled":     true,
			"minReplicas": 2,
			"maxReplicas": 100,
			"metrics": []map[string]any{
				{
					"type": "Resource",
					"resource": map[string]any{
						"name": "cpu",
						"target": map[string]any{
							"type":               "Utilization",
							"averageUtilization": 80,
						},
					},
				},
				{
					"type": "Resource",
					"resource": map[string]any{
						"name": "memory",
						"target": map[string]any{
							"type":               "Utilization",
							"averageUtilization": 70,
						},
					},
				},
			},
		},
		// TODO(berkayoz): Adjust the rock to support a stricter security context
		// Below is the workaround to revert https://github.com/coredns/helm/pull/184/
		"securityContext": map[string]any{
			"allowPrivilegeEscalation": true,
			"readOnlyRootFilesystem":   false,
			"capabilities": map[string]any{
				"drop": []string{},
			},
		},
	}

	if _, err := m.Apply(ctx, Chart, helm.StatePresent, values); err != nil {
		err = fmt.Errorf("failed to apply coredns: %w", err)
		return types.FeatureStatus{
			Enabled: false,
			Version: ImageTag,
			Message: fmt.Sprintf(deployFailedMsgTmpl, err),
		}, "", err
	}
	dnsIP, err := client.GetServiceClusterIP(ctx, "coredns", Chart.Namespace)
	if err != nil {
		err = fmt.Errorf("failed to retrieve the coredns service: %w", err)
		return types.FeatureStatus{
			Enabled: false,
			Version: ImageTag,
			Message: fmt.Sprintf(deployFailedMsgTmpl, err),
		}, "", err
	}

	return types.FeatureStatus{
		Enabled: true,
		Version: ImageTag,
		Message: fmt.Sprintf(enabledMsgTmpl, dnsIP),
	}, dnsIP, err
}

// serviceIP returns the ClusterIP for CoreDNS, keeping the stored IP unless another Service took
// it while DNS was disabled. Auto-assigned IPs are cleared to reallocate; pinned IPs return an error.
func serviceIP(ctx context.Context, client *kubernetes.Client, dns types.DNS, kubelet types.Kubelet) (string, error) {
	ip := kubelet.GetClusterDNS()
	if ip == "" {
		return "", nil
	}

	svc, found, err := client.FindServiceByClusterIP(ctx, ip)
	if err != nil {
		return "", fmt.Errorf("failed to check whether DNS service IP %s is in use: %w", ip, err)
	}
	if !found {
		if !dns.GetServiceIPPinned() {
			liveIP, err := client.GetServiceClusterIP(ctx, "coredns", Chart.Namespace)
			if err != nil && !apierrors.IsNotFound(err) {
				return "", fmt.Errorf("failed to retrieve the coredns service: %w", err)
			}
			if liveIP != "" && liveIP != corev1.ClusterIPNone {
				return liveIP, nil
			}
		}
		return ip, nil
	}
	if svc.Namespace == Chart.Namespace && svc.Name == "coredns" {
		return ip, nil
	}

	owner := svc.Namespace + "/" + svc.Name
	if dns.GetServiceIPPinned() {
		return "", fmt.Errorf("DNS service IP %s is already allocated to Service %s; delete that Service, or disable DNS and set a different dns.service-ip (an empty value lets Kubernetes pick one)", ip, owner)
	}
	log.FromContext(ctx).Info("DNS service IP is taken by another Service, allocating a new one", "ip", ip, "service", owner)
	return "", nil
}

// keepDeployedDynamicClusterIP keeps a dynamic (empty) deployed clusterIP if the live Service already
// has the desired address, avoiding an upgrade that only pins it.
func keepDeployedDynamicClusterIP(ctx context.Context, snap snap.Snap, m helm.Client, clusterIP string, serviceValues map[string]any) error {
	if clusterIP == "" {
		return nil
	}

	deployedConfig, deployed, err := m.GetDeployedConfig(ctx, Chart)
	if err != nil {
		return fmt.Errorf("failed to get deployed release config: %w", err)
	}
	if !deployed {
		return nil
	}
	deployedService, ok := deployedConfig["service"].(map[string]any)
	if !ok {
		return nil
	}
	deployedIP, hasDeployedIP := deployedService["clusterIP"]
	switch ip := deployedIP.(type) {
	case nil:
	case string:
		if ip != "" {
			return nil
		}
	default:
		return nil
	}

	client, err := snap.KubernetesClient("")
	if err != nil {
		return fmt.Errorf("failed to create kubernetes client: %w", err)
	}
	liveIP, err := client.GetServiceClusterIP(ctx, "coredns", Chart.Namespace)
	if apierrors.IsNotFound(err) {
		return nil
	}
	if err != nil {
		return fmt.Errorf("failed to retrieve the coredns service: %w", err)
	}
	if !utils.EqualIP(liveIP, clusterIP) {
		return nil
	}

	if hasDeployedIP {
		serviceValues["clusterIP"] = deployedIP
	} else {
		delete(serviceValues, "clusterIP")
	}
	return nil
}
