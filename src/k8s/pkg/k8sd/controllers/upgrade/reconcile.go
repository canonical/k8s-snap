package upgrade

import (
	"context"
	"fmt"
	"slices"
	"time"

	upgradesv1alpha "github.com/canonical/k8s/pkg/k8sd/crds/upgrades/v1alpha"
	"github.com/canonical/k8s/pkg/k8sd/features"
	"github.com/canonical/k8s/pkg/k8sd/types"
	upgradepkg "github.com/canonical/k8s/pkg/upgrade"
	"github.com/canonical/k8s/pkg/version"
	"github.com/go-logr/logr"
	corev1 "k8s.io/api/core/v1"
	apierrors "k8s.io/apimachinery/pkg/api/errors"
	"k8s.io/apimachinery/pkg/util/errors"
	"k8s.io/apimachinery/pkg/util/wait"
	"k8s.io/client-go/util/retry"
	ctrl "sigs.k8s.io/controller-runtime"
	ctrlclient "sigs.k8s.io/controller-runtime/pkg/client"
)

// Reconcile implements the Reconciler interface and wraps the reconcile method.
// Reconcile ensures that the reconciliation is requeued.
func (c *Controller) Reconcile(ctx context.Context, req ctrl.Request) (ctrl.Result, error) {
	res, err := c.reconcile(ctx, req)
	if err != nil {
		return ctrl.Result{}, fmt.Errorf("failed to reconcile: %w", err)
	}

	bareResult := res == ctrl.Result{}
	if bareResult {
		res = ctrl.Result{RequeueAfter: 5 * time.Minute}
	}

	return res, nil
}

// reconcile is the main reconciliation loop for the upgrade controller.
func (c *Controller) reconcile(ctx context.Context, req ctrl.Request) (ctrl.Result, error) {
	errs := []error{}
	var upgrade upgradesv1alpha.Upgrade
	if err := c.client.Get(ctx, req.NamespacedName, &upgrade); err == nil {
		res, err := c.reconcileUpgrade(ctx, &upgrade)
		if err != nil {
			return ctrl.Result{}, fmt.Errorf("failed to reconcile upgrade %q: %w", req.NamespacedName, err)
		}
		return res, nil
	} else if !apierrors.IsNotFound(err) {
		errs = append(errs, fmt.Errorf("failed to get upgrade %q: %w", req.NamespacedName, err))
	}

	var node corev1.Node
	if err := c.client.Get(ctx, req.NamespacedName, &node); err == nil {
		res, err := c.reconcileNode(ctx, &node)
		if err != nil {
			return ctrl.Result{}, fmt.Errorf("failed to reconcile node %q: %w", req.NamespacedName, err)
		}
		return res, nil
	} else if !apierrors.IsNotFound(err) {
		errs = append(errs, fmt.Errorf("failed to get node %q: %w", req.NamespacedName, err))
	}

	if len(errs) == 0 {
		c.logger.Info("No upgrade or node found to reconcile", "resource", req.NamespacedName)
	}

	return ctrl.Result{}, errors.NewAggregate(errs)
}

// reconcileNode handles the reconciliation of a node resource.
func (c *Controller) reconcileNode(ctx context.Context, node *corev1.Node) (ctrl.Result, error) {
	vStr, ok := node.Annotations[version.NodeAnnotationKey]
	if !ok {
		c.logger.WithValues("node", node.Name).Info("Node does not have a version annotation, skipping reconciliation.")
		return ctrl.Result{}, nil
	}

	var versionData version.Info
	if err := versionData.Decode([]byte(vStr)); err != nil {
		return ctrl.Result{}, fmt.Errorf("failed to decode version info for node %q: %w", node.Name, err)
	}

	c.logger.WithValues("node", node.Name, "version", versionData).Info("Reconciling node version.")

	var upgrade upgradesv1alpha.Upgrade
	if err := c.client.Get(ctx, ctrlclient.ObjectKey{
		Name: upgradepkg.GetName(versionData),
	}, &upgrade); err != nil && apierrors.IsNotFound(err) {
		c.logger.WithValues("node", node.Name, "version", versionData).Info("No upgrade found for this version, skipping reconciliation.")
		return ctrl.Result{}, nil
	} else if err != nil {
		return ctrl.Result{}, fmt.Errorf("failed to get upgrade for version %q: %w", versionData, err)
	}

	c.logger.Info("Found upgrade for node.", "node", node.Name, "upgrade", upgrade.Name, "phase", upgrade.Status.Phase)

	if upgrade.Status.Phase != upgradesv1alpha.UpgradePhaseNodeUpgrade {
		c.logger.WithValues("node", node.Name, "upgrade", upgrade.Name, "phase", upgrade.Status.Phase).Info("Upgrade is not in NodeUpgrade phase, skipping adding node to upgraded nodes.")
		return ctrl.Result{}, nil
	}

	if err := c.addToUpgradedNodes(ctx, &upgrade, node); err != nil {
		return ctrl.Result{}, fmt.Errorf("failed to add node %q to upgraded nodes: %w", node.Name, err)
	}

	c.logger.WithValues("node", node.Name, "upgrade", upgrade.Name).Info("Node reconciled successfully.")

	return ctrl.Result{}, nil
}

// reconcileUpgrade handles the reconciliation of an upgrade resource.
func (c *Controller) reconcileUpgrade(ctx context.Context, upgrade *upgradesv1alpha.Upgrade) (ctrl.Result, error) {
	c.logger.WithValues("upgrade", upgrade.Name, "phase", upgrade.Status.Phase).Info("Reconciling upgrade.")

	switch upgrade.Status.Phase {
	case upgradesv1alpha.UpgradePhaseNodeUpgrade:
		return c.reconcileStatusNodeUpgrade(ctx, upgrade)
	case upgradesv1alpha.UpgradePhaseFeatureUpgrade:
		return c.reconcileStatusFeatureUpgrade(ctx, upgrade)
	case upgradesv1alpha.UpgradePhaseCompleted:
		c.logger.WithValues("upgrade", upgrade.Name).Info("Upgrade completed.")
	case upgradesv1alpha.UpgradePhaseFailed:
		// TODO(Hue): (KU-3850) Include the failure reason (error) in the upgrade status.
		c.logger.WithValues("upgrade", upgrade.Name).Error(nil, "Upgrade has failed.")
		return ctrl.Result{}, fmt.Errorf("upgrade %q has failed", upgrade.Name)
	}

	return ctrl.Result{}, nil
}

// reconcileStatusNodeUpgrade checks if all nodes have been upgraded.
// If so, it transitions to the feature upgrade phase and notifies the feature controller.
func (c *Controller) reconcileStatusNodeUpgrade(ctx context.Context, upgrade *upgradesv1alpha.Upgrade) (ctrl.Result, error) {
	log := c.logger.WithValues("upgrade", upgrade.Name, "step", "node-upgrade")
	log.Info("Checking if all nodes have been upgraded.")

	allNodesUpgraded := func(u *upgradesv1alpha.Upgrade) (bool, error) {
		return c.allNodesUpgraded(ctx, u.Status.UpgradedNodes)
	}
	transitioned, err := c.transitionTo(ctx, upgrade, upgradesv1alpha.UpgradePhaseNodeUpgrade, upgradesv1alpha.UpgradePhaseFeatureUpgrade, allNodesUpgraded)
	if err != nil {
		return ctrl.Result{}, fmt.Errorf("failed to transition to %q phase: %w", upgradesv1alpha.UpgradePhaseFeatureUpgrade, err)
	}
	if !transitioned {
		return ctrl.Result{}, nil
	}
	log.Info(fmt.Sprintf("Transitioned to %q phase.", upgradesv1alpha.UpgradePhaseFeatureUpgrade))
	return ctrl.Result{}, nil
}

// reconcileStatusFeatureUpgrade triggers feature controllers to reconcile
// and waits for them to finish.
func (c *Controller) reconcileStatusFeatureUpgrade(ctx context.Context, upgrade *upgradesv1alpha.Upgrade) (ctrl.Result, error) {
	log := c.logger.WithValues("upgrade", upgrade.Name, "step", "feature-upgrade")

	log.Info("Waiting for feature controllers to be ready.")
	select {
	case <-c.featureControllerReadyCh:
	case <-time.After(c.featureControllerReadyTimeout):
		return ctrl.Result{}, fmt.Errorf("timed out waiting for feature controllers to be ready")
	}

	log.Info("Waiting for feature controllers to reconcile.")
	if err := c.waitForFeatureReconciliations(ctx, log); err != nil {
		return ctrl.Result{}, fmt.Errorf("failed to wait for feature reconciliations: %w", err)
	}

	log.Info("All feature have reconciled. Transitioning to completed phase.")
	transitioned, err := c.transitionTo(ctx, upgrade, upgradesv1alpha.UpgradePhaseFeatureUpgrade, upgradesv1alpha.UpgradePhaseCompleted, nil)
	if err != nil {
		return ctrl.Result{}, fmt.Errorf("failed to transition to %q phase: %w", upgradesv1alpha.UpgradePhaseCompleted, err)
	}
	if !transitioned {
		return ctrl.Result{}, nil
	}

	log.Info(fmt.Sprintf("Transitioned to %q phase.", upgradesv1alpha.UpgradePhaseCompleted))
	return ctrl.Result{}, nil
}

// allNodesUpgraded checks if all nodes in the cluster have been upgraded.
func (c *Controller) allNodesUpgraded(ctx context.Context, upgradedNodes []string) (bool, error) {
	log := c.logger.WithValues("step", "all-nodes-upgraded")

	// NOTE(Hue): Can Microcluster member name be different from the Kubernetes node name?
	// Yes, but we secretly rely on the fact that they are the same.
	// (KU-3749) This should be fixed in the future.
	nodeList := &corev1.NodeList{}
	if err := c.client.List(ctx, nodeList); err != nil {
		return false, fmt.Errorf("failed to list nodes: %w", err)
	}

	upgradedNodesMap := make(map[string]struct{})
	for _, n := range upgradedNodes {
		upgradedNodesMap[n] = struct{}{}
	}

	oldNodes := []string{}
	for _, node := range nodeList.Items {
		if _, ok := upgradedNodesMap[node.Name]; !ok {
			oldNodes = append(oldNodes, node.Name)
		}
	}

	if len(oldNodes) > 0 {
		log.Info("Some nodes are not upgraded yet", "oldNodes", oldNodes)
		return false, nil
	}

	return true, nil
}

func (c *Controller) waitForFeatureReconciliations(ctx context.Context, log logr.Logger) error {
	for name, ch := range c.featureToReconciledCh {
		if err := c.triggerFeature(name); err != nil {
			return fmt.Errorf("failed to trigger feature %q: %w", name, err)
		}

		timeout := time.After(c.featureControllerReconcileTimeout)

		select {
		case <-ctx.Done():
			return ctx.Err()
		case <-timeout:
			// TODO(Hue): (KU-3227) Do something about failed feature reconciliations.
			return fmt.Errorf("timed out waiting for feature %q to get reconciled", name)
		case <-ch:
			log.Info(fmt.Sprintf("feature %q have reconciled.", name))
		}
	}

	return nil
}

// conflictBackoff gives the cached client time to observe the latest upgrade before giving up.
var conflictBackoff = wait.Backoff{Steps: 8, Duration: 20 * time.Millisecond, Factor: 2, Jitter: 0.1}

// transitionTo moves the upgrade from one phase to another if it is still in the from phase and,
// when ready is set, ready holds for its latest status. It returns whether the phase changed.
func (c *Controller) transitionTo(ctx context.Context, upgrade *upgradesv1alpha.Upgrade, from, to upgradesv1alpha.UpgradePhase, ready func(*upgradesv1alpha.Upgrade) (bool, error)) (bool, error) {
	transitioned := false
	err := retry.RetryOnConflict(conflictBackoff, func() error {
		if err := c.client.Get(ctx, ctrlclient.ObjectKey{Name: upgrade.Name}, upgrade); err != nil {
			return fmt.Errorf("failed to get upgrade: %w", err)
		}
		if upgrade.Status.Phase != from {
			c.logger.Info("Upgrade left phase, skipping transition.", "upgrade", upgrade.Name, "from", from, "phase", upgrade.Status.Phase)
			return nil
		}
		if ready != nil {
			if ok, err := ready(upgrade); err != nil || !ok {
				return err
			}
		}
		p := ctrlclient.MergeFromWithOptions(upgrade.DeepCopy(), ctrlclient.MergeFromWithOptimisticLock{})
		upgrade.Status.Phase = to
		if err := c.client.Status().Patch(ctx, upgrade, p); err != nil {
			return err
		}
		transitioned = true
		return nil
	})
	return transitioned, err
}

// addToUpgradedNodes adds the given node to the list of upgraded nodes in the upgrade resource.
func (c *Controller) addToUpgradedNodes(ctx context.Context, upgrade *upgradesv1alpha.Upgrade, node *corev1.Node) error {
	log := c.logger.WithValues("node", node.Name, "upgrade", upgrade.Name)
	return retry.RetryOnConflict(conflictBackoff, func() error {
		if err := c.client.Get(ctx, ctrlclient.ObjectKey{Name: upgrade.Name}, upgrade); err != nil {
			return fmt.Errorf("failed to get upgrade: %w", err)
		}
		if upgrade.Status.Phase != upgradesv1alpha.UpgradePhaseNodeUpgrade {
			log.Info("Upgrade left NodeUpgrade phase, skipping.", "phase", upgrade.Status.Phase)
			return nil
		}
		if slices.Contains(upgrade.Status.UpgradedNodes, node.Name) {
			log.Info("Node already in upgraded nodes list, skipping.")
			return nil
		}
		p := ctrlclient.MergeFromWithOptions(upgrade.DeepCopy(), ctrlclient.MergeFromWithOptimisticLock{})
		upgrade.Status.UpgradedNodes = append(upgrade.Status.UpgradedNodes, node.Name)
		return c.client.Status().Patch(ctx, upgrade, p)
	})
}

func (c *Controller) triggerFeature(name types.FeatureName) error {
	switch name {
	case features.Network:
		c.notifyNetworkFeature()
	case features.Gateway:
		c.notifyGatewayFeature()
	case features.Ingress:
		c.notifyIngressFeature()
	case features.LoadBalancer:
		c.notifyLoadBalancerFeature()
	case features.LocalStorage:
		c.notifyLocalStorageFeature()
	case features.MetricsServer:
		c.notifyMetricsServerFeature()
	case features.DNS:
		c.notifyDNSFeature()
	default:
		return fmt.Errorf("unknown feature %q", name)
	}

	return nil
}
