---
myst:
  html_meta:
    description: "Upgrade notes for Canonical Kubernetes snap, including version-specific migration steps and compatibility changes between releases."
---

# Upgrade notes

This page contains version-specific upgrade steps and compatibility changes between releases of the {{product}} snap. For general upgrade steps, see the [how to upgrade guide](/snap/howto/upgrades.md).

## Upgrade 1.35 to 1.36

### Datastore upgrade considerations

{{product}} 1.36 removes the `k8s-dqlite` datastore that was deprecated in
1.35. The `post-refresh` hook rejects the upgrade if the cluster still uses it,
and there is no migration path. Check the datastore in use before refreshing:

```
sudo k8s status
```

If the `datastore` line reports anything other than `etcd`, `external` or
`disabled`, stay on 1.35 or deploy a new cluster backed by etcd.

### Perform the upgrade

```
sudo snap refresh k8s --channel=1.36-classic/stable
```

All components will be updated automatically, including Cilium (1.19.4),
MetalLB (0.16.1) and the Gateway API CRDs (v1.4.1).

### Verify the upgrade

Check the `k8s` snap version has been updated and the cluster is back in the
`Ready` state.

```
snap info k8s
sudo k8s status --wait-ready
```

### Optional: switch to the Cilium kube-proxy replacement

Clusters bootstrapped on 1.36 with the default Cilium network do not deploy
`kube-proxy`. Instead, Cilium handles service routing in eBPF. Upgraded
clusters keep running `kube-proxy`: the refresh deliberately leaves the
existing datapath in place, so moving to the eBPF replacement is an explicit
opt-in.

#### Check Cilium devices

Before opting in, make sure Cilium manages the cluster-facing,
LoadBalancer/VIP and default-route interfaces.

Check which devices Cilium currently manages. The `Devices:` line in the
Cilium agent status lists them, whether they come from the
`k8sd/v1alpha1/cilium/devices` annotation or from auto-detection:

```
sudo k8s kubectl -n kube-system exec ds/cilium -- cilium-dbg status | grep Devices
```

The default-route interface (shown by `ip route show default`), plus your
cluster-facing and LoadBalancer/VIP interfaces, must appear in that list. If
one is missing, for example a bridge or bond device that auto-detection
ignores, set the `k8sd/v1alpha1/cilium/devices` annotation. When set, the
annotation replaces auto-detection, so list all required interfaces, including
those Cilium already manages. The following example uses an explicit list;
wildcards such as `eth+` are also supported:

```
sudo k8s set annotations="k8sd/v1alpha1/cilium/devices=eth0,eth1,eth2"
```

#### Switch to the replacement

To adopt the kube-proxy replacement on an upgraded cluster:

```
sudo k8s set network.kube-proxy-enabled=false
```

Each node stops its `kube-proxy` service and removes the iptables rules it
installed. Verify that services are still reachable and that `kube-proxy` is no
longer running:

```
sudo k8s status
sudo snap services k8s
```

```{warning}
This changes how service traffic is routed on every node. Roll it out during a
maintenance window and validate your workloads afterwards.

Disabling `kube-proxy` on 1.36 is not reversible while the network feature is
enabled. If you try to set `network.kube-proxy-enabled` back to `true`, it will
be rejected as long as the default Cilium network is in use.
```

## Upgrade 1.34 to 1.35

```{note}
{{product}} 1.35 upgrades the container runtime to containerd v2. If you
maintain custom containerd configuration or tooling, validate compatibility
before refreshing.
```

Simply run:

```
sudo snap refresh k8s --channel=1.35-classic/stable
```

All components will be updated automatically.

### Verify the upgrade

Check the `k8s` snap version has been updated and the cluster is back in the
`Ready` state.

```
snap info k8s
sudo k8s status --wait-ready
```

## Upgrade 1.33 to 1.34

Simply run:

```bash
sudo snap refresh k8s --channel=1.34-classic/stable
```

All components will be updated automatically.

### Verify the upgrade

Check the `k8s` snap version has been updated and the cluster is back in the
`Ready` state.

```
snap info k8s
sudo k8s status --wait-ready
```

## Upgrade 1.32 to 1.33

If you are not using dual stack networking, you can simply run:

```bash
sudo snap refresh k8s --channel=1.33-classic/stable
```

All components will be updated automatically.

### Additional steps for dual-stack environments

If your cluster is configured with dual stack networking (IPv4 and IPv6),
you’ll need to make a manual adjustment before refreshing. {{product}} 1.33
includes Cilium v1.17, which introduces a stricter requirement for dual stack:
each node must report both IPv4 and IPv6 addresses to the API server.
If this is not satisfied, the Cilium agent pods will fail to start.
For each node in the cluster:

- Update the `--node-ip` flag in the kubelet configuration file
`/var/snap/k8s/common/args/kubelet` to include both the IPv4 and IPv6 addresses
(comma-separated) from the network interface that is used to connect the node
to the cluster network:

```bash
--node-ip=<IPv4>,<IPv6>
```

- Restart the `kubelet` service

```bash
sudo systemctl restart snap.k8s.kubelet.service
```

- Restart the Cilium DaemonSet:

```bash
sudo k8s kubectl rollout restart daemonset cilium -n kube-system
```

Now you can run the snap `refresh` command to perform the upgrade.

### Verify the upgrade

Check the `k8s` snap version has been updated and the cluster is back in the
`Ready` state.

```
snap info k8s
sudo k8s status --wait-ready
```
