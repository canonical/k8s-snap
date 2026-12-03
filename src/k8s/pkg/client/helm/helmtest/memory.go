package helmtest

import (
	"context"
	"io"
	"time"

	"github.com/canonical/k8s/pkg/client/helm"
	"helm.sh/helm/v3/pkg/action"
	"helm.sh/helm/v3/pkg/chartutil"
	kubefake "helm.sh/helm/v3/pkg/kube/fake"
	"helm.sh/helm/v3/pkg/storage"
	"helm.sh/helm/v3/pkg/storage/driver"
)

// NewMemoryClient returns a helm.Client backed by in-memory storage and a fake kube client.
func NewMemoryClient(manifestsBaseDir string, namespace string) (helm.Client, *storage.Storage) {
	mem := driver.NewMemory()
	mem.SetNamespace(namespace)
	store := storage.Init(mem)

	client := helm.NewClientWithActionConfig(
		manifestsBaseDir,
		time.Minute,
		10,
		func(_ context.Context, _ string) (*action.Configuration, error) {
			return &action.Configuration{
				Releases:     store,
				Capabilities: chartutil.DefaultCapabilities.Copy(),
				KubeClient: &kubefake.PrintingKubeClient{
					Out: io.Discard,
				},
				Log: func(string, ...any) {},
			}, nil
		},
	)
	return client, store
}
