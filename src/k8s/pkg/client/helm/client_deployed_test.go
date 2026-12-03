package helm_test

import (
	"os"
	"path/filepath"
	"testing"

	"github.com/canonical/k8s/pkg/client/helm"
	"github.com/canonical/k8s/pkg/client/helm/helmtest"
	. "github.com/onsi/gomega"
	releasepkg "helm.sh/helm/v3/pkg/release"
	"helm.sh/helm/v3/pkg/storage"
)

func writeDeployedTestChart(t *testing.T, baseDir, relDir, version string) helm.InstallableChart {
	t.Helper()
	chartDir := filepath.Join(baseDir, relDir)
	if err := os.MkdirAll(filepath.Join(chartDir, "templates"), 0o755); err != nil {
		t.Fatal(err)
	}
	chartYAML := "apiVersion: v2\nname: test-chart\nversion: " + version + "\n"
	if err := os.WriteFile(filepath.Join(chartDir, "Chart.yaml"), []byte(chartYAML), 0o600); err != nil {
		t.Fatal(err)
	}
	valuesYAML := "defaultKey: from-chart\ndevices: null\n"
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
	return helm.InstallableChart{
		Name:         "test-release",
		Namespace:    "kube-system",
		ManifestPath: relDir,
	}
}

func mustLastDeployedTestRelease(t *testing.T, store *storage.Storage, name string) *releasepkg.Release {
	t.Helper()
	rel, err := store.Last(name)
	if err != nil {
		t.Fatalf("failed to get last release %s: %v", name, err)
	}
	return rel
}

func TestGetDeployedConfig_NotInstalled(t *testing.T) {
	g := NewWithT(t)
	baseDir := t.TempDir()
	chart := writeDeployedTestChart(t, baseDir, "charts/test", "0.1.0")
	c, _ := helmtest.NewMemoryClient(baseDir, "kube-system")

	cfg, deployed, err := c.GetDeployedConfig(t.Context(), chart)
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(deployed).To(BeFalse())
	g.Expect(cfg).To(BeNil())
}

func TestGetDeployedConfig_PendingOrFailed(t *testing.T) {
	g := NewWithT(t)
	baseDir := t.TempDir()
	chart := writeDeployedTestChart(t, baseDir, "charts/test", "0.1.0")
	c, store := helmtest.NewMemoryClient(baseDir, "kube-system")

	_, err := c.Apply(t.Context(), chart, helm.StatePresent, map[string]any{
		"service": map[string]any{"clusterIP": "10.152.183.10"},
	})
	g.Expect(err).NotTo(HaveOccurred())

	rel := mustLastDeployedTestRelease(t, store, chart.Name)
	rel.Info.Status = releasepkg.StatusFailed
	g.Expect(store.Update(rel)).To(Succeed())

	cfg, deployed, err := c.GetDeployedConfig(t.Context(), chart)
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(deployed).To(BeFalse())
	g.Expect(cfg).To(BeNil())

	rel.Info.Status = releasepkg.StatusPendingInstall
	g.Expect(store.Update(rel)).To(Succeed())

	cfg, deployed, err = c.GetDeployedConfig(t.Context(), chart)
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(deployed).To(BeFalse())
	g.Expect(cfg).To(BeNil())
}

func TestGetDeployedConfig_Deployed(t *testing.T) {
	g := NewWithT(t)
	baseDir := t.TempDir()
	chart := writeDeployedTestChart(t, baseDir, "charts/test", "0.1.0")
	c, _ := helmtest.NewMemoryClient(baseDir, "kube-system")

	values := map[string]any{
		"service": map[string]any{
			"clusterIP": "10.152.183.10",
		},
		"replicaCount": float64(2),
	}
	_, err := c.Apply(t.Context(), chart, helm.StatePresent, values)
	g.Expect(err).NotTo(HaveOccurred())

	cfg, deployed, err := c.GetDeployedConfig(t.Context(), chart)
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(deployed).To(BeTrue())
	g.Expect(cfg).To(HaveKey("service"))
	svc, ok := cfg["service"].(map[string]any)
	g.Expect(ok).To(BeTrue())
	g.Expect(svc["clusterIP"]).To(Equal("10.152.183.10"))

	// Mutating the returned map does not alter stored release state.
	svc["clusterIP"] = "mutated"
	cfg2, deployed2, err := c.GetDeployedConfig(t.Context(), chart)
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(deployed2).To(BeTrue())
	svc2 := cfg2["service"].(map[string]any)
	g.Expect(svc2["clusterIP"]).To(Equal("10.152.183.10"))
}

func TestGetDeployedConfig_FailedRevisionOverDeployedRevisionReturnsDeployedConfig(t *testing.T) {
	g := NewWithT(t)
	baseDir := t.TempDir()
	chart := writeDeployedTestChart(t, baseDir, "charts/test", "0.1.0")
	c, store := helmtest.NewMemoryClient(baseDir, "kube-system")

	values := map[string]any{
		"service": map[string]any{
			"clusterIP": "10.152.183.10",
		},
	}
	_, err := c.Apply(t.Context(), chart, helm.StatePresent, values)
	g.Expect(err).NotTo(HaveOccurred())

	rel1 := mustLastDeployedTestRelease(t, store, chart.Name)
	g.Expect(rel1.Version).To(Equal(1))
	g.Expect(rel1.Info.Status).To(Equal(releasepkg.StatusDeployed))

	rel2 := &releasepkg.Release{
		Name:      chart.Name,
		Namespace: chart.Namespace,
		Version:   2,
		Info: &releasepkg.Info{
			Status: releasepkg.StatusFailed,
		},
		Config: map[string]any{
			"service": map[string]any{
				"clusterIP": "10.152.183.99",
			},
		},
	}
	g.Expect(store.Create(rel2)).To(Succeed())

	// A newer failed revision does not hide the active deployed revision.
	cfg, deployed, err := c.GetDeployedConfig(t.Context(), chart)
	g.Expect(err).NotTo(HaveOccurred())
	g.Expect(deployed).To(BeTrue())
	g.Expect(cfg).To(HaveKey("service"))
	svc := cfg["service"].(map[string]any)
	g.Expect(svc["clusterIP"]).To(Equal("10.152.183.10"))
}
