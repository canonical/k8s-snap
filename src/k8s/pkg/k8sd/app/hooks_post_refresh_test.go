package app

import (
	"context"
	"testing"

	"github.com/canonical/k8s/pkg/client/kubernetes"
	upgradesv1alpha "github.com/canonical/k8s/pkg/k8sd/crds/upgrades/v1alpha"
	snapmock "github.com/canonical/k8s/pkg/snap/mock"
	upgradepkg "github.com/canonical/k8s/pkg/upgrade"
	"github.com/canonical/k8s/pkg/version"
	. "github.com/onsi/gomega"
	corev1 "k8s.io/api/core/v1"
	apierrors "k8s.io/apimachinery/pkg/api/errors"
	metav1 "k8s.io/apimachinery/pkg/apis/meta/v1"
	versionutil "k8s.io/apimachinery/pkg/util/version"
	ctrlclient "sigs.k8s.io/controller-runtime/pkg/client"
	ctrlfake "sigs.k8s.io/controller-runtime/pkg/client/fake"
)

func versionedNode(t *testing.T, name string, info version.Info) *corev1.Node {
	t.Helper()
	b, err := info.Encode()
	if err != nil {
		t.Fatalf("failed to encode version info: %v", err)
	}
	return &corev1.Node{ObjectMeta: metav1.ObjectMeta{
		Name:        name,
		Annotations: map[string]string{version.NodeAnnotationKey: string(b)},
	}}
}

func TestPerformPostUpgrade(t *testing.T) {
	thisVer := versionutil.MustParse("1.34.0")
	upgradeName := upgradepkg.GetName(version.Info{Revision: "100", KubernetesVersion: thisVer})
	otherName := upgradepkg.GetName(version.Info{Revision: "90", KubernetesVersion: thisVer})

	setup := func(g *WithT, objs ...ctrlclient.Object) (*App, ctrlclient.Client) {
		scheme, err := kubernetes.NewScheme()
		g.Expect(err).NotTo(HaveOccurred())
		fakeClient := ctrlfake.NewClientBuilder().
			WithScheme(scheme).
			WithObjects(objs...).
			WithStatusSubresource(&upgradesv1alpha.Upgrade{}).
			Build()
		return &App{snap: &snapmock.Snap{Mock: snapmock.Mock{
			Revision:              "100",
			NodeKubernetesVersion: thisVer,
			KubernetesClient:      &kubernetes.Client{Client: fakeClient},
		}}}, fakeClient
	}

	t.Run("RevisitAcrossNodes", func(t *testing.T) {
		g := NewWithT(t)
		ctx := context.Background()
		oldInfo := version.Info{Revision: "90", KubernetesVersion: thisVer}
		app, fakeClient := setup(g,
			versionedNode(t, "node1", oldInfo),
			versionedNode(t, "node2", oldInfo),
			versionedNode(t, "node3", oldInfo),
			&upgradesv1alpha.Upgrade{
				ObjectMeta: metav1.ObjectMeta{Name: upgradeName},
				Status: upgradesv1alpha.UpgradeStatus{
					Phase:         upgradesv1alpha.UpgradePhaseCompleted,
					Strategy:      upgradesv1alpha.UpgradeStrategyInPlace,
					UpgradedNodes: []string{"node1", "node2", "node3"},
				},
			},
		)

		var upgrade upgradesv1alpha.Upgrade
		for i, node := range []string{"node1", "node2", "node3"} {
			g.Expect(app.performPostUpgrade(ctx, &mockStateForUpgradeTest{name: node})).To(Succeed())

			g.Expect(fakeClient.Get(ctx, ctrlclient.ObjectKey{Name: upgradeName}, &upgrade)).To(Succeed())
			g.Expect(upgrade.Status.Phase).To(Equal(upgradesv1alpha.UpgradePhaseNodeUpgrade))
			g.Expect(upgrade.Status.UpgradedNodes).To(ConsistOf([]string{"node1", "node2", "node3"}[:i+1]))
		}
	})

	t.Run("JoinsInProgressUpgradeForAnotherVersion", func(t *testing.T) {
		g := NewWithT(t)
		ctx := context.Background()
		app, fakeClient := setup(g, &upgradesv1alpha.Upgrade{
			ObjectMeta: metav1.ObjectMeta{Name: otherName},
			Status: upgradesv1alpha.UpgradeStatus{
				Phase:         upgradesv1alpha.UpgradePhaseFeatureUpgrade,
				Strategy:      upgradesv1alpha.UpgradeStrategyRollingUpgrade,
				UpgradedNodes: []string{"node1", "node2"},
			},
		})

		g.Expect(app.performPostUpgrade(ctx, &mockStateForUpgradeTest{name: "node3"})).To(Succeed())

		var upgrade upgradesv1alpha.Upgrade
		g.Expect(fakeClient.Get(ctx, ctrlclient.ObjectKey{Name: otherName}, &upgrade)).To(Succeed())
		g.Expect(upgrade.Status.Phase).To(Equal(upgradesv1alpha.UpgradePhaseNodeUpgrade))
		g.Expect(upgrade.Status.Strategy).To(Equal(upgradesv1alpha.UpgradeStrategyRollingUpgrade))
		g.Expect(upgrade.Status.UpgradedNodes).To(ConsistOf("node1", "node2", "node3"))

		err := fakeClient.Get(ctx, ctrlclient.ObjectKey{Name: upgradeName}, &upgradesv1alpha.Upgrade{})
		g.Expect(apierrors.IsNotFound(err)).To(BeTrue())
	})
}
