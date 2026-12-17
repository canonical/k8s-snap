---
myst:
  html_meta:
    description: "Explanation of Kubernetes clustering in Canonical Kubernetes, including k8sd's role in cluster coordination."
---

# Clustering

Kubernetes clustering allows you to manage a group of hosts as a single entity.
This enables applications to be deployed across a cluster of machines without
tying them specifically to one host, providing high availability and
scalability. In {{product}} the addition of `k8sd` to the Kubernetes
ecosystem introduces enhanced capabilities for cluster coordination and
management.

## Kubernetes cluster topology

A Kubernetes cluster consists of at least one control plane node and multiple
worker nodes. Each node is a server (physical or virtual) that runs
[Kubernetes components]. In {{product}}, the components are bundled
inside the `k8s-snap`. The cluster's topology divides responsibilities between
the control plane node(s) and the worker nodes, ensuring efficient management
and scheduling of workloads.

This is the overview of a {{product}} cluster:

```{figure} /assets/diagrams/cluster-topology.svg
   :alt: A control plane node and a worker node each run the k8s snap. On both, k8sd configures the Kubernetes services, which manage the workload pods. The worker's k8sd interacts with the control plane's k8sd, and the worker forwards API requests to the control plane.
```

## The role of `k8sd` in Kubernetes clustering

`k8sd` plays a vital role in the {{product}} architecture, enhancing
the functionality of both the Control Plane and Worker nodes through the use
of [Microcluster]. This component simplifies cluster management tasks, such as
adding or removing nodes and integrating them into the cluster. It also
manages essential features like DNS and networking within the cluster,
streamlining the entire process for a more efficient operation.

## Integration into the Kubernetes cluster topology

For {{product}}, the detailed view of the two types of node is as
follows:

### Control plane node

The control plane node orchestrates the cluster, making decisions about
scheduling, deployment and management. With the addition of `k8sd`, the control
plane node's components include:

- **API Server (kube-apiserver)**: Acts as the front-end for the Kubernetes
    control plane. It exposes the Kubernetes API and is the central management
    entity through which all components and external users interact.
- **Scheduler (kube-scheduler)**: Responsible for allocating pods to nodes
    based on various criteria such as resource availability and constraints.
- **Controller Manager (kube-controller-manager)**: Runs controller processes
    that regulate the state of the cluster, ensuring the desired state matches
    the observed state.
- **etcd**: A fast, embedded, persistent in-memory key-value store with
    Raft consensus used to store all cluster data.
- **k8sd**: Implements and exposes the operations functionality needed for
    managing the Kubernetes cluster.

### Worker node

Worker nodes are responsible for running the applications and workloads. Worker
nodes, can interact with the `k8sd` API, gaining capabilities to manage its
entire life-cycle. Their components include:

- **Local API Server Proxy**: This component forwards requests to the control
    plane nodes.
- **Kubelet**: Communicates with the control plane node and manages the
    containers running on the machine according to the configurations provided
    by the user.
- **Container Runtime**: The software responsible for running containers. In
    {{product}} the runtime is `containerd`.

<!-- LINKS -->

[Kubernetes Components]: https://kubernetes.io/docs/concepts/overview/components/
[Microcluster]: https://github.com/canonical/microcluster
