package kubernetes

import (
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"testing"

	. "github.com/onsi/gomega"
	apiextensionsv1 "k8s.io/apiextensions-apiserver/pkg/apis/apiextensions/v1"
	metav1 "k8s.io/apimachinery/pkg/apis/meta/v1"
	"k8s.io/client-go/rest"
)

func TestCRDEstablished(t *testing.T) {
	tests := []struct {
		name           string
		crdName        string
		handler        http.HandlerFunc
		expectedResult bool
		expectedError  string
	}{
		{
			name:    "CRD is established",
			crdName: "upgrades.k8sd.io",
			handler: func(w http.ResponseWriter, r *http.Request) {
				crd := &apiextensionsv1.CustomResourceDefinition{
					ObjectMeta: metav1.ObjectMeta{Name: "upgrades.k8sd.io"},
					Status: apiextensionsv1.CustomResourceDefinitionStatus{
						Conditions: []apiextensionsv1.CustomResourceDefinitionCondition{
							{
								Type:   apiextensionsv1.Established,
								Status: apiextensionsv1.ConditionTrue,
							},
						},
					},
				}
				w.Header().Set("Content-Type", "application/json")
				json.NewEncoder(w).Encode(crd)
			},
			expectedResult: true,
		},
		{
			name:    "CRD exists but not established",
			crdName: "upgrades.k8sd.io",
			handler: func(w http.ResponseWriter, r *http.Request) {
				crd := &apiextensionsv1.CustomResourceDefinition{
					ObjectMeta: metav1.ObjectMeta{Name: "upgrades.k8sd.io"},
					Status: apiextensionsv1.CustomResourceDefinitionStatus{
						Conditions: []apiextensionsv1.CustomResourceDefinitionCondition{
							{
								Type:   apiextensionsv1.Established,
								Status: apiextensionsv1.ConditionFalse,
							},
						},
					},
				}
				w.Header().Set("Content-Type", "application/json")
				json.NewEncoder(w).Encode(crd)
			},
			expectedResult: false,
		},
		{
			name:    "CRD exists but no conditions",
			crdName: "upgrades.k8sd.io",
			handler: func(w http.ResponseWriter, r *http.Request) {
				crd := &apiextensionsv1.CustomResourceDefinition{
					ObjectMeta: metav1.ObjectMeta{Name: "upgrades.k8sd.io"},
				}
				w.Header().Set("Content-Type", "application/json")
				json.NewEncoder(w).Encode(crd)
			},
			expectedResult: false,
		},
		{
			name:    "CRD does not exist",
			crdName: "upgrades.k8sd.io",
			handler: func(w http.ResponseWriter, r *http.Request) {
				w.Header().Set("Content-Type", "application/json")
				w.WriteHeader(http.StatusNotFound)
				json.NewEncoder(w).Encode(metav1.Status{
					Status: metav1.StatusFailure,
					Reason: metav1.StatusReasonNotFound,
					Code:   http.StatusNotFound,
				})
			},
			expectedResult: false,
		},
		{
			name:    "API server error",
			crdName: "upgrades.k8sd.io",
			handler: func(w http.ResponseWriter, r *http.Request) {
				w.WriteHeader(http.StatusInternalServerError)
			},
			expectedError: "failed to get CRD",
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			g := NewWithT(t)

			server := httptest.NewServer(tt.handler)
			defer server.Close()

			client := &Client{
				config: &rest.Config{Host: server.URL},
			}

			result, err := client.CRDEstablished(context.Background(), tt.crdName)

			if tt.expectedError != "" {
				g.Expect(err).To(HaveOccurred())
				g.Expect(err.Error()).To(ContainSubstring(tt.expectedError))
			} else {
				g.Expect(err).ToNot(HaveOccurred())
				g.Expect(result).To(Equal(tt.expectedResult))
			}
		})
	}
}

func TestCRDDiscoverable(t *testing.T) {
	crd := &apiextensionsv1.CustomResourceDefinition{
		Spec: apiextensionsv1.CustomResourceDefinitionSpec{
			Group: "k8sd.io",
			Names: apiextensionsv1.CustomResourceDefinitionNames{Plural: "upgrades"},
			Versions: []apiextensionsv1.CustomResourceDefinitionVersion{
				{Name: "v1alpha", Served: true},
				{Name: "v1beta", Served: false},
			},
		},
	}

	tests := []struct {
		name           string
		handler        http.HandlerFunc
		expectedResult bool
		expectedError  string
	}{
		{
			name: "CRD resource present in discovery",
			handler: func(w http.ResponseWriter, r *http.Request) {
				w.Header().Set("Content-Type", "application/json")
				_ = json.NewEncoder(w).Encode(&metav1.APIResourceList{
					GroupVersion: "k8sd.io/v1alpha",
					APIResources: []metav1.APIResource{{Name: "upgrades"}},
				})
			},
			expectedResult: true,
		},
		{
			name: "group version not yet in discovery",
			handler: func(w http.ResponseWriter, r *http.Request) {
				w.Header().Set("Content-Type", "application/json")
				w.WriteHeader(http.StatusNotFound)
				_ = json.NewEncoder(w).Encode(&metav1.Status{
					TypeMeta: metav1.TypeMeta{APIVersion: "v1", Kind: "Status"},
					Status:   metav1.StatusFailure,
					Reason:   metav1.StatusReasonNotFound,
					Code:     http.StatusNotFound,
				})
			},
			expectedResult: false,
		},
		{
			name: "group exists without resource",
			handler: func(w http.ResponseWriter, r *http.Request) {
				w.Header().Set("Content-Type", "application/json")
				_ = json.NewEncoder(w).Encode(&metav1.APIResourceList{
					GroupVersion: "k8sd.io/v1alpha",
					APIResources: []metav1.APIResource{{Name: "other"}},
				})
			},
			expectedResult: false,
		},
		{
			name: "discovery server error",
			handler: func(w http.ResponseWriter, r *http.Request) {
				w.WriteHeader(http.StatusInternalServerError)
			},
			expectedError: "failed to query discovery for k8sd.io/v1alpha",
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			g := NewWithT(t)

			server := httptest.NewServer(tt.handler)
			defer server.Close()

			client := &Client{config: &rest.Config{Host: server.URL}}
			result, err := client.CRDDiscoverable(crd)

			if tt.expectedError != "" {
				g.Expect(err).To(HaveOccurred())
				g.Expect(err.Error()).To(ContainSubstring(tt.expectedError))
			} else {
				g.Expect(err).ToNot(HaveOccurred())
				g.Expect(result).To(Equal(tt.expectedResult))
			}
		})
	}
}

func TestApplyCRDsRetriesConflictAndWaitsForDiscovery(t *testing.T) {
	g := NewWithT(t)

	var putAttempts, discoveryAttempts int
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		switch {
		case r.Method == http.MethodGet && r.URL.Path == "/apis/apiextensions.k8s.io/v1/customresourcedefinitions/upgrades.k8sd.io":
			_ = json.NewEncoder(w).Encode(&apiextensionsv1.CustomResourceDefinition{
				ObjectMeta: metav1.ObjectMeta{Name: "upgrades.k8sd.io", ResourceVersion: "1"},
				Status: apiextensionsv1.CustomResourceDefinitionStatus{
					Conditions: []apiextensionsv1.CustomResourceDefinitionCondition{
						{Type: apiextensionsv1.Established, Status: apiextensionsv1.ConditionTrue},
					},
				},
			})
		case r.Method == http.MethodPut && r.URL.Path == "/apis/apiextensions.k8s.io/v1/customresourcedefinitions/upgrades.k8sd.io":
			putAttempts++
			if putAttempts == 1 {
				w.WriteHeader(http.StatusConflict)
				_ = json.NewEncoder(w).Encode(&metav1.Status{
					TypeMeta: metav1.TypeMeta{APIVersion: "v1", Kind: "Status"},
					Status:   metav1.StatusFailure,
					Reason:   metav1.StatusReasonConflict,
					Code:     http.StatusConflict,
				})
				return
			}
			_ = json.NewEncoder(w).Encode(&apiextensionsv1.CustomResourceDefinition{
				ObjectMeta: metav1.ObjectMeta{Name: "upgrades.k8sd.io", ResourceVersion: "2"},
			})
		case r.Method == http.MethodGet && r.URL.Path == "/apis/k8sd.io/v1alpha":
			discoveryAttempts++
			if discoveryAttempts == 1 {
				w.WriteHeader(http.StatusNotFound)
				_ = json.NewEncoder(w).Encode(&metav1.Status{
					TypeMeta: metav1.TypeMeta{APIVersion: "v1", Kind: "Status"},
					Status:   metav1.StatusFailure,
					Reason:   metav1.StatusReasonNotFound,
					Code:     http.StatusNotFound,
				})
				return
			}
			_ = json.NewEncoder(w).Encode(&metav1.APIResourceList{
				GroupVersion: "k8sd.io/v1alpha",
				APIResources: []metav1.APIResource{{Name: "upgrades"}},
			})
		default:
			w.WriteHeader(http.StatusNotFound)
		}
	}))
	defer server.Close()

	client := &Client{config: &rest.Config{Host: server.URL}}
	err := client.ApplyCRDs(context.Background())
	g.Expect(err).ToNot(HaveOccurred())
	g.Expect(putAttempts).To(Equal(2))
	g.Expect(discoveryAttempts).To(Equal(2))
}
