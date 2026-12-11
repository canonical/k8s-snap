---
myst:
  html_meta:
    description: "How to enable, disable and configure the default network plugin in Canonical Kubernetes."
---

# How to use the default Network

<!-- SPREAD SUITE: snap_bootstrapped -->

{{product}} includes a high-performance, advanced network plugin
called Cilium. The network component allows cluster administrators to leverage
software-defined networking to automatically scale and secure network policies
across their cluster.

## Prerequisites

This guide assumes the following:

- You have root or sudo access to the machine.
- You have a bootstrapped {{product}} cluster (see the [Getting
  Started][getting-started-guide] guide).

## Check Network status

Find out whether Network is enabled or disabled with the following command:

```
sudo k8s status
```

<!-- SPREAD
sudo k8s status | grep "network:                  enabled"
-->

The default state for the cluster is `network enabled`.

## Enable Network

To enable Network, run:

```
sudo k8s enable network
```

<!-- SPREAD
sudo k8s get network | grep "enabled: true"
# Make sure cluster is fully up before continuing 
sudo k8s kubectl rollout status daemonset/cilium -n kube-system --timeout=10m
sudo k8s kubectl rollout status deployment/cilium-operator -n kube-system --timeout=10m
sudo k8s kubectl rollout status deployment/coredns -n kube-system --timeout=10m
sudo k8s kubectl wait --for=condition=Ready pods --all -n kube-system --timeout=10m
-->

For more information on the command, execute:

```
sudo k8s enable --help
```

<!-- SPREAD
sudo k8s enable --help | grep "Enable one of network, dns"
-->

## Configure Network

It is not possible to reconfigure the network on a running cluster as this will
lead to unreachable pods/services and nodes. Any configuration options the CNI
needs to be aware of (e.g. pod and service CIDR, IPv6 support) are set during
the cluster bootstrap (`k8s bootstrap` command).

### Check Network details

Let's look at the detailed status of the network as reported by Cilium.

First, find the name of a running Cilium pod:

```
sudo k8s kubectl get pod -n kube-system -l k8s-app=cilium
```

This lists one Cilium pod per node. For example, on a multi-node cluster, the output may look like this:

<!-- SPREAD SKIP -->

```
NAME           READY   STATUS    RESTARTS      AGE
cilium-l7mpd   1/1     Running   1 (58m ago)   2d14h
cilium-v4c7m   1/1     Running   1 (58m ago)   44h
```

<!-- SPREAD SKIP END -->

Once you have a pod name, replace `<cilium-pod-name>` in the following command to see Cilium's status:

<!-- SPREAD SKIP -->

```
sudo k8s kubectl exec -it <cilium-pod-name> -n kube-system -c cilium-agent \
  -- cilium status
```

<!-- SPREAD SKIP END -->

<!-- SPREAD
CILIUM_POD=$(sudo k8s kubectl get pod -n kube-system -l k8s-app=cilium -o jsonpath='{.items[0].metadata.name}')
sudo k8s kubectl exec "$CILIUM_POD" -n kube-system -c cilium-agent -- cilium status
-->

You should see a wide range of metrics and configuration values for your cluster.

## Disable Network

You can `disable` the built-in network:

``` {warning}
   If you have an active cluster, disabling Network may impact external
   access to services within your cluster.
   Ensure that you have alternative configurations in place before
   disabling Network.
```

If your underlying network is Cilium you will have to run
`sudo k8s disable gateway` before disabling network.

<!-- SPREAD 
if [ "${SCENARIO_MODE}" != "true" ]; then
  sudo k8s disable gateway
  sudo k8s disable network
  sudo k8s get network | grep "enabled: false"
fi
-->

<!-- SPREAD SKIP -->

```
sudo k8s disable network
```

<!-- SPREAD SKIP END -->

For more information on this command, run:

```
sudo k8s disable --help
```

<!-- SPREAD
sudo k8s disable --help | grep "Disable one of network, dns"
-->

<!-- LINKS -->

[getting-started-guide]: ../../tutorial/getting-started
