package types_test

import (
	"testing"

	"github.com/canonical/k8s/pkg/k8sd/types"
	"github.com/canonical/k8s/pkg/utils"
	. "github.com/onsi/gomega"
)

func TestSetDefaults(t *testing.T) {
	g := NewWithT(t)
	clusterConfig := types.ClusterConfig{}

	// Set defaults
	expectedConfig := types.ClusterConfig{
		Network: types.Network{
			Enabled:     utils.Pointer(false),
			PodCIDR:     utils.Pointer("10.1.0.0/16"),
			ServiceCIDR: utils.Pointer("10.152.183.0/24"),
		},
		APIServer: types.APIServer{
			SecurePort:        utils.Pointer(6443),
			AuthorizationMode: utils.Pointer("Node,RBAC"),
		},
		Datastore: types.Datastore{
			Type:          utils.Pointer("etcd"),
			K8sDqlitePort: utils.Pointer(9000),
			EtcdPort:      utils.Pointer(2379),
			EtcdPeerPort:  utils.Pointer(2380),
		},
		Kubelet: types.Kubelet{
			ClusterDomain: utils.Pointer("cluster.local"),
		},
		DNS: types.DNS{
			Enabled:             utils.Pointer(false),
			UpstreamNameservers: utils.Pointer([]string{"/etc/resolv.conf"}),
		},
		LocalStorage: types.LocalStorage{
			Enabled:       utils.Pointer(false),
			LocalPath:     utils.Pointer("/var/snap/k8s/common/rawfile-storage"),
			ReclaimPolicy: utils.Pointer("Delete"),
			Default:       utils.Pointer(true),
		},
		LoadBalancer: types.LoadBalancer{
			Enabled:        utils.Pointer(false),
			CIDRs:          utils.Pointer([]string{}),
			L2Mode:         utils.Pointer(true),
			L2Interfaces:   utils.Pointer([]string{}),
			BGPMode:        utils.Pointer(false),
			BGPLocalASN:    utils.Pointer(0),
			BGPPeerAddress: utils.Pointer(""),
			BGPPeerASN:     utils.Pointer(0),
			BGPPeerPort:    utils.Pointer(0),
		},
		MetricsServer: types.MetricsServer{
			Enabled: utils.Pointer(true),
		},
		Gateway: types.Gateway{
			Enabled: utils.Pointer(false),
		},
		Ingress: types.Ingress{
			Enabled:             utils.Pointer(false),
			DefaultTLSSecret:    utils.Pointer(""),
			EnableProxyProtocol: utils.Pointer(false),
		},
	}

	clusterConfig.SetDefaults()
	g.Expect(clusterConfig).To(Equal(expectedConfig))

	t.Run("DNSEnabledDefaultCIDR", func(t *testing.T) {
		g := NewWithT(t)
		cfg := types.ClusterConfig{
			DNS: types.DNS{
				Enabled: utils.Pointer(true),
			},
		}
		cfg.SetDefaults()
		g.Expect(cfg.Kubelet.GetClusterDNS()).To(Equal("10.152.183.10"))
	})

	t.Run("DNSEnabledCustomDualStackCIDR", func(t *testing.T) {
		t.Run("IPv4First", func(t *testing.T) {
			g := NewWithT(t)
			cfg := types.ClusterConfig{
				Network: types.Network{
					ServiceCIDR: utils.Pointer("10.96.0.0/12,fd01::/108"),
				},
				DNS: types.DNS{
					Enabled: utils.Pointer(true),
				},
			}
			cfg.SetDefaults()
			g.Expect(cfg.Kubelet.GetClusterDNS()).To(Equal("10.96.0.10"))
		})

		t.Run("IPv6First", func(t *testing.T) {
			g := NewWithT(t)
			cfg := types.ClusterConfig{
				Network: types.Network{
					ServiceCIDR: utils.Pointer("fd01::/108,10.96.0.0/12"),
				},
				DNS: types.DNS{
					Enabled: utils.Pointer(true),
				},
			}
			cfg.SetDefaults()
			g.Expect(cfg.Kubelet.GetClusterDNS()).To(Equal("fd01::a"))
		})
	})

	t.Run("DNSEnabledExplicitClusterDNS", func(t *testing.T) {
		g := NewWithT(t)
		cfg := types.ClusterConfig{
			DNS: types.DNS{
				Enabled: utils.Pointer(true),
			},
			Kubelet: types.Kubelet{
				ClusterDNS: utils.Pointer("10.152.183.50"),
			},
		}
		cfg.SetDefaults()
		g.Expect(cfg.Kubelet.GetClusterDNS()).To(Equal("10.152.183.50"))
	})

	t.Run("DNSEnabledSmallServiceCIDR", func(t *testing.T) {
		g := NewWithT(t)
		cfg := types.ClusterConfig{
			Network: types.Network{
				ServiceCIDR: utils.Pointer("10.152.183.0/28"),
			},
			DNS: types.DNS{
				Enabled: utils.Pointer(true),
			},
		}
		cfg.SetDefaults()
		g.Expect(cfg.Kubelet.ClusterDNS).To(BeNil())
	})
}
