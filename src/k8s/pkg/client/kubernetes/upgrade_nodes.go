package kubernetes

import (
	"context"
	"fmt"
	"slices"

	upgradesv1alpha "github.com/canonical/k8s/pkg/k8sd/crds/upgrades/v1alpha"
	"github.com/canonical/k8s/pkg/log"
	upgradepkg "github.com/canonical/k8s/pkg/upgrade"
	"github.com/canonical/k8s/pkg/version"
	corev1 "k8s.io/api/core/v1"
	apierrors "k8s.io/apimachinery/pkg/api/errors"
	"k8s.io/client-go/util/retry"
	ctrlclient "sigs.k8s.io/controller-runtime/pkg/client"
)

// MarkNodeUpgraded adds nodeName to the named upgrade, creating it if needed, and sets it to NodeUpgrade.
// Active upgrades keep their strategy and recorded nodes; finished ones restart unless every node runs them.
func (c *Client) MarkNodeUpgraded(ctx context.Context, name, nodeName string, strategy upgradesv1alpha.UpgradeStrategy) error {
	log := log.FromContext(ctx).WithValues("upgrade", name, "node", nodeName)

	if err := c.Create(ctx, upgradesv1alpha.NewUpgrade(name)); err != nil && !apierrors.IsAlreadyExists(err) {
		return fmt.Errorf("failed to create upgrade: %w", err)
	}

	return retry.RetryOnConflict(retry.DefaultBackoff, func() error {
		upgrade := &upgradesv1alpha.Upgrade{}
		if err := c.Get(ctx, ctrlclient.ObjectKey{Name: name}, upgrade); err != nil {
			return fmt.Errorf("failed to get upgrade: %w", err)
		}

		upgradedNodes := upgrade.Status.UpgradedNodes
		effectiveStrategy := strategy
		switch upgrade.Status.Phase {
		case upgradesv1alpha.UpgradePhaseNodeUpgrade, upgradesv1alpha.UpgradePhaseFeatureUpgrade:
			if slices.Contains(upgradedNodes, nodeName) {
				log.Info("Node already marked as upgraded, nothing to do.")
				return nil
			}
			if upgrade.Status.Strategy != "" {
				effectiveStrategy = upgrade.Status.Strategy
			}
		case "", upgradesv1alpha.UpgradePhaseCompleted, upgradesv1alpha.UpgradePhaseFailed:
			onVersion, allOnVersion, err := c.nodesOnUpgradeVersion(ctx, name, nodeName)
			if err != nil {
				return err
			}
			// This node's annotation may still show the old version, so it counts as on the version.
			if upgrade.Status.Phase == upgradesv1alpha.UpgradePhaseCompleted && allOnVersion {
				log.Info("Upgrade already completed on all nodes, nothing to do.")
				return nil
			}
			if upgrade.Status.Phase != "" {
				log.Info("Restarting finished upgrade", "previousPhase", upgrade.Status.Phase)
			}
			upgradedNodes = onVersion
		}
		if !slices.Contains(upgradedNodes, nodeName) {
			upgradedNodes = append(upgradedNodes, nodeName)
		}

		p := ctrlclient.MergeFromWithOptions(upgrade.DeepCopy(), ctrlclient.MergeFromWithOptimisticLock{})
		upgrade.Status = upgradesv1alpha.UpgradeStatus{
			UpgradedNodes: upgradedNodes,
			Phase:         upgradesv1alpha.UpgradePhaseNodeUpgrade,
			Strategy:      effectiveStrategy,
		}
		return c.Status().Patch(ctx, upgrade, p)
	})
}

// nodesOnUpgradeVersion returns the nodes whose version annotation matches the named upgrade,
// and whether that covers every node in the cluster other than nodeName.
func (c *Client) nodesOnUpgradeVersion(ctx context.Context, name, nodeName string) ([]string, bool, error) {
	nodes := &corev1.NodeList{}
	if err := c.List(ctx, nodes); err != nil {
		return nil, false, fmt.Errorf("failed to list nodes: %w", err)
	}

	var names []string
	all := true
	for _, node := range nodes.Items {
		var info version.Info
		raw, ok := node.Annotations[version.NodeAnnotationKey]
		if ok && info.Decode([]byte(raw)) == nil && upgradepkg.GetName(info) == name {
			names = append(names, node.Name)
		} else if node.Name != nodeName {
			all = false
		}
	}
	return names, all, nil
}
