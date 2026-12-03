package kubernetes

import (
	"context"
	"sync/atomic"
	"testing"

	upgradesv1alpha "github.com/canonical/k8s/pkg/k8sd/crds/upgrades/v1alpha"
	upgradepkg "github.com/canonical/k8s/pkg/upgrade"
	"github.com/canonical/k8s/pkg/version"
	. "github.com/onsi/gomega"
	corev1 "k8s.io/api/core/v1"
	metav1 "k8s.io/apimachinery/pkg/apis/meta/v1"
	versionutil "k8s.io/apimachinery/pkg/util/version"
	ctrlclient "sigs.k8s.io/controller-runtime/pkg/client"
	"sigs.k8s.io/controller-runtime/pkg/client/fake"
	"sigs.k8s.io/controller-runtime/pkg/client/interceptor"
)

func TestMarkNodeUpgraded(t *testing.T) {
	scheme, err := NewScheme()
	if err != nil {
		t.Fatalf("failed to create scheme: %v", err)
	}

	ctx := context.Background()
	k8sVersion := versionutil.MustParse("1.34.0")
	target := version.Info{Revision: "100", KubernetesVersion: k8sVersion}
	other := version.Info{Revision: "90", KubernetesVersion: k8sVersion}
	upgradeName := upgradepkg.GetName(target)

	node := func(name string, info version.Info) *corev1.Node {
		b, err := info.Encode()
		if err != nil {
			t.Fatalf("failed to encode version info: %v", err)
		}
		return &corev1.Node{ObjectMeta: metav1.ObjectMeta{
			Name:        name,
			Annotations: map[string]string{version.NodeAnnotationKey: string(b)},
		}}
	}
	upgradeWith := func(status upgradesv1alpha.UpgradeStatus) *upgradesv1alpha.Upgrade {
		return &upgradesv1alpha.Upgrade{ObjectMeta: metav1.ObjectMeta{Name: upgradeName}, Status: status}
	}

	for _, tc := range []struct {
		name     string
		existing *upgradesv1alpha.Upgrade
		nodes    []*corev1.Node
		node     string
		expected upgradesv1alpha.UpgradeStatus
	}{
		{
			name:  "CreatesUpgradeWithNodesOnItsVersion",
			nodes: []*corev1.Node{node("node1", other), node("node2", target)},
			node:  "node3",
			expected: upgradesv1alpha.UpgradeStatus{
				Phase:         upgradesv1alpha.UpgradePhaseNodeUpgrade,
				Strategy:      upgradesv1alpha.UpgradeStrategyInPlace,
				UpgradedNodes: []string{"node2", "node3"},
			},
		},
		{
			name: "RestartsCompletedUpgradeOnRevisit",
			existing: upgradeWith(upgradesv1alpha.UpgradeStatus{
				Phase:         upgradesv1alpha.UpgradePhaseCompleted,
				Strategy:      upgradesv1alpha.UpgradeStrategyInPlace,
				UpgradedNodes: []string{"node1", "node2", "node3"},
			}),
			nodes: []*corev1.Node{node("node1", target), node("node2", other), node("node3", other)},
			node:  "node1",
			expected: upgradesv1alpha.UpgradeStatus{
				Phase:         upgradesv1alpha.UpgradePhaseNodeUpgrade,
				Strategy:      upgradesv1alpha.UpgradeStrategyInPlace,
				UpgradedNodes: []string{"node1"},
			},
		},
		{
			name: "KeepsCompletedUpgradeWhenAllNodesOnVersion",
			existing: upgradeWith(upgradesv1alpha.UpgradeStatus{
				Phase:         upgradesv1alpha.UpgradePhaseCompleted,
				Strategy:      upgradesv1alpha.UpgradeStrategyInPlace,
				UpgradedNodes: []string{"node1", "node2", "node3"},
			}),
			nodes: []*corev1.Node{node("node1", target), node("node2", target), node("node3", target)},
			node:  "node3",
			expected: upgradesv1alpha.UpgradeStatus{
				Phase:         upgradesv1alpha.UpgradePhaseCompleted,
				Strategy:      upgradesv1alpha.UpgradeStrategyInPlace,
				UpgradedNodes: []string{"node1", "node2", "node3"},
			},
		},
		{
			name: "KeepsCompletedUpgradeForNodeWithStaleAnnotation",
			existing: upgradeWith(upgradesv1alpha.UpgradeStatus{
				Phase:         upgradesv1alpha.UpgradePhaseCompleted,
				Strategy:      upgradesv1alpha.UpgradeStrategyInPlace,
				UpgradedNodes: []string{"node1", "node2"},
			}),
			nodes: []*corev1.Node{node("node1", target), node("node2", target), node("node3", other)},
			node:  "node3",
			expected: upgradesv1alpha.UpgradeStatus{
				Phase:         upgradesv1alpha.UpgradePhaseCompleted,
				Strategy:      upgradesv1alpha.UpgradeStrategyInPlace,
				UpgradedNodes: []string{"node1", "node2"},
			},
		},
		{
			name: "RestartsFailedUpgrade",
			existing: upgradeWith(upgradesv1alpha.UpgradeStatus{
				Phase:         upgradesv1alpha.UpgradePhaseFailed,
				Strategy:      upgradesv1alpha.UpgradeStrategyInPlace,
				UpgradedNodes: []string{"node1", "node2"},
			}),
			nodes: []*corev1.Node{node("node1", other), node("node2", other)},
			node:  "node2",
			expected: upgradesv1alpha.UpgradeStatus{
				Phase:         upgradesv1alpha.UpgradePhaseNodeUpgrade,
				Strategy:      upgradesv1alpha.UpgradeStrategyInPlace,
				UpgradedNodes: []string{"node2"},
			},
		},
		{
			name: "JoinsUpgradeInFeatureUpgradePhaseKeepingStrategy",
			existing: upgradeWith(upgradesv1alpha.UpgradeStatus{
				Phase:         upgradesv1alpha.UpgradePhaseFeatureUpgrade,
				Strategy:      upgradesv1alpha.UpgradeStrategyRollingUpgrade,
				UpgradedNodes: []string{"node1", "node2"},
			}),
			nodes: []*corev1.Node{node("node1", target), node("node2", target), node("node3", other)},
			node:  "node3",
			expected: upgradesv1alpha.UpgradeStatus{
				Phase:         upgradesv1alpha.UpgradePhaseNodeUpgrade,
				Strategy:      upgradesv1alpha.UpgradeStrategyRollingUpgrade,
				UpgradedNodes: []string{"node1", "node2", "node3"},
			},
		},
		{
			name: "KeepsFeatureUpgradeWhenNodeAlreadyRecorded",
			existing: upgradeWith(upgradesv1alpha.UpgradeStatus{
				Phase:         upgradesv1alpha.UpgradePhaseFeatureUpgrade,
				Strategy:      upgradesv1alpha.UpgradeStrategyRollingUpgrade,
				UpgradedNodes: []string{"node1", "node2"},
			}),
			nodes: []*corev1.Node{node("node1", target), node("node2", target)},
			node:  "node2",
			expected: upgradesv1alpha.UpgradeStatus{
				Phase:         upgradesv1alpha.UpgradePhaseFeatureUpgrade,
				Strategy:      upgradesv1alpha.UpgradeStrategyRollingUpgrade,
				UpgradedNodes: []string{"node1", "node2"},
			},
		},
	} {
		t.Run(tc.name, func(t *testing.T) {
			g := NewWithT(t)
			builder := fake.NewClientBuilder().WithScheme(scheme).WithStatusSubresource(&upgradesv1alpha.Upgrade{})
			for _, n := range tc.nodes {
				builder = builder.WithObjects(n)
			}
			if tc.existing != nil {
				builder = builder.WithObjects(tc.existing)
			}
			client := &Client{Client: builder.Build()}

			err := client.MarkNodeUpgraded(ctx, upgradeName, tc.node, upgradesv1alpha.UpgradeStrategyInPlace)
			g.Expect(err).NotTo(HaveOccurred())

			fetched := &upgradesv1alpha.Upgrade{}
			g.Expect(client.Get(ctx, ctrlclient.ObjectKey{Name: upgradeName}, fetched)).To(Succeed())
			g.Expect(fetched.Status.Phase).To(Equal(tc.expected.Phase))
			g.Expect(fetched.Status.Strategy).To(Equal(tc.expected.Strategy))
			g.Expect(fetched.Status.UpgradedNodes).To(ConsistOf(tc.expected.UpgradedNodes))
		})
	}

	t.Run("RetriesOnConflict", func(t *testing.T) {
		g := NewWithT(t)
		existing := upgradeWith(upgradesv1alpha.UpgradeStatus{
			Phase:         upgradesv1alpha.UpgradePhaseNodeUpgrade,
			Strategy:      upgradesv1alpha.UpgradeStrategyInPlace,
			UpgradedNodes: []string{"node1"},
		})

		var patches atomic.Int32
		fakeClient := fake.NewClientBuilder().
			WithScheme(scheme).
			WithObjects(existing).
			WithStatusSubresource(existing).
			WithInterceptorFuncs(interceptor.Funcs{
				SubResourcePatch: func(ctx context.Context, c ctrlclient.Client, subResource string, obj ctrlclient.Object, patch ctrlclient.Patch, opts ...ctrlclient.SubResourcePatchOption) error {
					// Another node joins between our read and our patch.
					if patches.Add(1) == 1 {
						current := &upgradesv1alpha.Upgrade{}
						if err := c.Get(ctx, ctrlclient.ObjectKeyFromObject(obj), current); err != nil {
							return err
						}
						current.Status.UpgradedNodes = append(current.Status.UpgradedNodes, "node2")
						if err := c.Status().Update(ctx, current); err != nil {
							return err
						}
					}
					return c.SubResource(subResource).Patch(ctx, obj, patch, opts...)
				},
			}).
			Build()
		client := &Client{Client: fakeClient}

		err := client.MarkNodeUpgraded(ctx, upgradeName, "node3", upgradesv1alpha.UpgradeStrategyInPlace)
		g.Expect(err).NotTo(HaveOccurred())
		g.Expect(patches.Load()).To(BeNumerically(">=", 2))

		fetched := &upgradesv1alpha.Upgrade{}
		g.Expect(client.Get(ctx, ctrlclient.ObjectKey{Name: upgradeName}, fetched)).To(Succeed())
		g.Expect(fetched.Status.UpgradedNodes).To(ConsistOf("node1", "node2", "node3"))
	})
}
