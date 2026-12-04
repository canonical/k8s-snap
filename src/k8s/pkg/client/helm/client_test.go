package helm

import (
	"context"
	"io"
	"os"
	"path/filepath"
	"testing"
	"time"

	. "github.com/onsi/gomega"
	"helm.sh/helm/v3/pkg/action"
	"helm.sh/helm/v3/pkg/chartutil"
	kubefake "helm.sh/helm/v3/pkg/kube/fake"
	releasepkg "helm.sh/helm/v3/pkg/release"
	"helm.sh/helm/v3/pkg/storage"
	"helm.sh/helm/v3/pkg/storage/driver"
)

func writeTestChart(t *testing.T, baseDir, relDir, version string) InstallableChart {
	t.Helper()
	chartDir := filepath.Join(baseDir, relDir)
	if err := os.MkdirAll(filepath.Join(chartDir, "templates"), 0o755); err != nil {
		t.Fatal(err)
	}
	chartYAML := "apiVersion: v2\nname: test-chart\nversion: " + version + "\n"
	if err := os.WriteFile(filepath.Join(chartDir, "Chart.yaml"), []byte(chartYAML), 0o600); err != nil {
		t.Fatal(err)
	}
	valuesYAML := "defaultKey: from-chart\ndevices: null\nimage:\n  repository: ghcr.io/canonical/cilium\n  tag: default-" + version + "\n"
	if err := os.WriteFile(filepath.Join(chartDir, "values.yaml"), []byte(valuesYAML), 0o600); err != nil {
		t.Fatal(err)
	}
	cmTemplate := `apiVersion: v1
kind: ConfigMap
metadata:
  name: test-cm
  namespace: {{ .Release.Namespace }}
data:
  values: {{ .Values | toJson | quote }}
`
	if err := os.WriteFile(filepath.Join(chartDir, "templates", "configmap.yaml"), []byte(cmTemplate), 0o600); err != nil {
		t.Fatal(err)
	}
	return InstallableChart{
		Name:         "test-release",
		Namespace:    "kube-system",
		ManifestPath: relDir,
	}
}

func newMemoryHelmClient(t *testing.T, baseDir string) (*client, *storage.Storage) {
	t.Helper()
	mem := driver.NewMemory()
	mem.SetNamespace("kube-system")
	store := storage.Init(mem)

	c := &client{
		manifestsBaseDir: baseDir,
		timeout:          time.Minute,
		maxHistory:       10,
		newConfig: func(_ context.Context, _ string) (*action.Configuration, error) {
			return &action.Configuration{
				Releases:     store,
				Capabilities: chartutil.DefaultCapabilities.Copy(),
				KubeClient: &kubefake.PrintingKubeClient{
					Out: io.Discard,
				},
				Log: func(string, ...any) {},
			}, nil
		},
	}
	return c, store
}

func TestApply_SingleOwnerDropsRemovedAndOutOfBandValues(t *testing.T) {
	g := NewWithT(t)
	baseDir := t.TempDir()
	chart := writeTestChart(t, baseDir, "charts/test", "0.1.0")
	c, store := newMemoryHelmClient(t, baseDir)

	changed, err := c.Apply(t.Context(), chart, StatePresent, map[string]any{
		"foo":   "bar",
		"stale": "present-initially",
	})
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(changed).To(BeTrue())

	// Omitting "stale" on upgrade resets removed keys instead of reusing them.
	changed, err = c.Apply(t.Context(), chart, StatePresent, map[string]any{
		"foo": "bar",
	})
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(changed).To(BeTrue())

	rel, err := store.Last(chart.Name)
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(rel.Version).To(Equal(2))
	g.Expect(rel.Config).To(Equal(map[string]any{"foo": "bar"}))

	// Re-applying identical values is a no-op with no extra Helm revision.
	changed, err = c.Apply(t.Context(), chart, StatePresent, map[string]any{
		"foo": "bar",
	})
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(changed).To(BeFalse())

	rel, err = store.Last(chart.Name)
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(rel.Version).To(Equal(2))
}

func TestApply_NilValuesIdempotent(t *testing.T) {
	g := NewWithT(t)
	baseDir := t.TempDir()
	chart := writeTestChart(t, baseDir, "charts/nil-vals", "0.1.0")
	c, store := newMemoryHelmClient(t, baseDir)

	changed, err := c.Apply(t.Context(), chart, StatePresent, nil)
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(changed).To(BeTrue())

	changed, err = c.Apply(t.Context(), chart, StatePresent, nil)
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(changed).To(BeFalse())

	rel, err := store.Last(chart.Name)
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(rel.Version).To(Equal(1))
}

func TestApply_RetainKeysPreservesSharedSubsectionsAndDropsRemovedKeys(t *testing.T) {
	g := NewWithT(t)
	baseDir := t.TempDir()
	chart := writeTestChart(t, baseDir, "charts/cilium", "1.20.0")
	chart.RetainKeys = []string{"ingressController", "gatewayAPI"}
	c, store := newMemoryHelmClient(t, baseDir)

	changed, err := c.Apply(t.Context(), chart, StatePresent, map[string]any{
		"kubeProxyReplacement": true,
		"devices":              "eth0",
	})
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(changed).To(BeTrue())

	changed, err = c.Apply(t.Context(), chart, StateUpgradeOnly, map[string]any{
		"gatewayAPI": map[string]any{
			"enabled": true,
			"gatewayClass": map[string]any{
				"create": "false",
			},
		},
	})
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(changed).To(BeTrue())

	// Reconciling without "devices" drops it while RetainKeys keeps "gatewayAPI".
	changed, err = c.Apply(t.Context(), chart, StatePresent, map[string]any{
		"kubeProxyReplacement": true,
	})
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(changed).To(BeTrue())

	rel, err := store.Last(chart.Name)
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(rel.Config).To(Equal(map[string]any{
		"kubeProxyReplacement": true,
		"gatewayAPI": map[string]any{
			"enabled": true,
			"gatewayClass": map[string]any{
				"create": "false",
			},
		},
	}))

	changed, err = c.Apply(t.Context(), chart, StateUpgradeOnly, map[string]any{
		"gatewayAPI": map[string]any{
			"enabled": false,
		},
	})
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(changed).To(BeTrue())

	rel, err = store.Last(chart.Name)
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(rel.Config).To(Equal(map[string]any{
		"kubeProxyReplacement": true,
		"gatewayAPI": map[string]any{
			"enabled": false,
		},
	}))

	changed, err = c.Apply(t.Context(), chart, StateUpgradeOnly, map[string]any{
		"gatewayAPI": map[string]any{
			"enabled": false,
		},
	})
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(changed).To(BeFalse())
}

func TestApply_UpgradeDropsStaleImageOverrideAndRetainsCiliumSubsections(t *testing.T) {
	g := NewWithT(t)
	baseDir := t.TempDir()
	newerChart := writeTestChart(t, baseDir, "charts/cilium-1.20.0", "1.20.0")
	newerChart.RetainKeys = []string{"ingressController", "gatewayAPI"}
	olderChart := writeTestChart(t, baseDir, "charts/cilium-1.17.1", "1.17.1")
	olderChart.RetainKeys = []string{"ingressController", "gatewayAPI"}
	c, store := newMemoryHelmClient(t, baseDir)

	changed, err := c.Apply(t.Context(), newerChart, StatePresent, map[string]any{
		"image": map[string]any{
			"repository": "ghcr.io/canonical/cilium",
			"tag":        "1.20.0-ck0",
		},
		"operator": map[string]any{
			"image": map[string]any{
				"repository": "ghcr.io/canonical/cilium-operator",
				"tag":        "1.20.0-ck0",
			},
		},
		"routingMode": "tunnel",
	})
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(changed).To(BeTrue())

	changed, err = c.Apply(t.Context(), newerChart, StateUpgradeOnly, map[string]any{
		"ingressController": map[string]any{"enabled": true},
		"gatewayAPI":        map[string]any{"enabled": true},
	})
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(changed).To(BeTrue())

	// Upgrading with desired values that omit "image" and "operator" drops the old image overrides while keeping retained Cilium subsections.
	changed, err = c.Apply(t.Context(), olderChart, StatePresent, map[string]any{
		"routingMode": "tunnel",
	})
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(changed).To(BeTrue())

	rel, err := store.Last(olderChart.Name)
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(rel.Config).To(Equal(map[string]any{
		"routingMode":       "tunnel",
		"ingressController": map[string]any{"enabled": true},
		"gatewayAPI":        map[string]any{"enabled": true},
	}))
	g.Expect(rel.Config).NotTo(HaveKey("image"))
	g.Expect(rel.Config).NotTo(HaveKey("operator"))
	g.Expect(rel.Manifest).NotTo(ContainSubstring("1.20.0-ck0"))
	g.Expect(rel.Manifest).To(ContainSubstring("default-1.17.1"))

	// If a pending upgrade already recorded newer desired values, StateUpgradeOnly recovers from that revision instead of an older deployed release.
	rel.Info.Status = releasepkg.StatusPendingUpgrade
	g.Expect(store.Update(rel)).To(Succeed())

	changed, err = c.Apply(t.Context(), olderChart, StateUpgradeOnly, map[string]any{
		"gatewayAPI": map[string]any{"enabled": false},
	})
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(changed).To(BeTrue())

	rel, err = store.Last(olderChart.Name)
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(rel.Config).NotTo(HaveKey("image"))
	g.Expect(rel.Config).NotTo(HaveKey("operator"))
	g.Expect(rel.Manifest).NotTo(ContainSubstring("1.20.0-ck0"))
	g.Expect(rel.Config["ingressController"]).To(Equal(map[string]any{"enabled": true}))
	g.Expect(rel.Config["gatewayAPI"]).To(Equal(map[string]any{"enabled": false}))
}
