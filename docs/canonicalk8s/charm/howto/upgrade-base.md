---
myst:
  html_meta:
    description: "How to move the machines running the k8s and k8s-worker charms to a newer Ubuntu LTS release, in place or by replacing worker units."
---

# How to upgrade the Ubuntu base of {{product}} charm units

Each release of the `k8s` and `k8s-worker` charms supports a set of Ubuntu LTS
releases. When the version you want to upgrade to no longer supports the
Ubuntu release your machines run, move the machines to a supported release
while the cluster is still on its current version, then upgrade {{product}}.
For example, the 1.36 charms don't support Ubuntu 22.04 LTS, so a cluster on
Ubuntu 22.04 LTS moves to Ubuntu 24.04 LTS while it is on 1.35.

The examples in this guide move units from Ubuntu 22.04 LTS to Ubuntu 24.04
LTS, which Juju calls the `ubuntu@22.04` and `ubuntu@24.04` bases, on the
`1.35/stable` channel. Replace the bases, the channel and the release names
with the ones for your upgrade.

This guide covers the machines that run the `k8s` and `k8s-worker` charms.
Other applications in the model, such as an external `etcd` cluster, need
their own base upgrade.

## Choose a method

There are two ways to move units to the new Ubuntu release:

- **In place**: upgrade the operating system of each existing machine with
  `juju upgrade-machine` and `do-release-upgrade`. The machines keep their
  disks, addresses and Kubernetes node names.
- **Replace (blue-green)**: deploy a new worker application on the new
  Ubuntu release, move the workloads to its nodes, then remove the old
  application. No machine runs a release upgrade.

| Units | In place | Replace (blue-green) |
|---|---|---|
| Control plane (`k8s`) | Yes | No |
| Workers (`k8s-worker`) | Yes | Yes |

Control-plane units can only be upgraded in place. A new control-plane node
joins the cluster as a unit of the same `k8s` application, and Juju creates
new units on the application's base. While the `k8s` application runs its
build for the old Ubuntu release, Juju refuses to place a unit on a machine
with the new release:

```text
ERROR acquiring machine to host unit "k8s/4": cannot assign unit "k8s/4" to machine 5: base does not match: unit has "ubuntu@22.04", machine has "ubuntu@24.04"
```

A second `k8s` application would form a separate cluster instead of joining
the existing one.

For worker units, choose for each worker application:

- **In place** keeps everything that is tied to the machine: data in local
  volumes, labels and taints added with `kubectl`, and IP addresses. Each
  upgraded unit can't be managed by Juju until the whole application is
  refreshed.
- **Replace** needs capacity for the new machines alongside the old ones and
  gives the workers a new application name. Data on the old machines is
  deleted with them. See {ref}`Before you replace workers <upgrade-base-before-replace>`.

Whichever method you choose for the workers, upgrade them first, then
upgrade the control plane in place:

1. Upgrade the workers of each `k8s-worker` application, either
   {ref}`in place <upgrade-base-workers-in-place>` or by
   {ref}`replacing them <upgrade-base-replace-workers>`.
2. {ref}`Upgrade the control-plane units in place <upgrade-base-control-plane>`,
   leaving the leader until last.

## Prerequisites

- A {{product}} cluster deployed with the `k8s` and `k8s-worker` charms, on
  a channel that publishes builds for both the old and the new Ubuntu
  release. For example, `1.35/stable` has builds for Ubuntu 22.04 LTS and
  Ubuntu 24.04 LTS. If you are on an earlier version, first follow the
  [minor upgrade steps][minor-upgrades] one version at a time until you reach
  such a channel.
- Juju 3.6 for the controller, the model and the client. Juju 4.0 removes the
  `upgrade-machine` command used for in-place upgrades.
- At least three `k8s` units, so the Kubernetes API and the datastore stay
  available while one control-plane machine is down. With a single `k8s`
  unit, the API is unavailable while that machine is upgraded.
- Spare capacity: room on the other nodes for the workloads of the node you
  drain or, to replace workers, machines for the new worker units.
- A recent backup of your cluster data and workloads. See the
  [backup and restore guide][backup-restore].

```{warning}
`juju upgrade-machine` cannot be undone. Test this procedure on a
non-production cluster first.
```

## Run Kubernetes commands on a control-plane unit

The steps in this guide run `kubectl` through the `k8s` snap on a
control-plane unit:

```bash
juju ssh <control-plane-unit> -- sudo k8s kubectl get nodes
```

Replace `<control-plane-unit>` with a `k8s` unit, such as `k8s/0`. While you
upgrade a control-plane machine, use a unit on a **different** machine,
because the command talks to the API server on the unit's own machine, which
is down during its upgrade.

(upgrade-base-health)=

## Check the cluster health

Check the cluster before you start, and again before each machine. Resolve
any problem before you continue: upgrading a control-plane machine takes one
datastore member down, so a cluster that is already degraded can lose quorum.

Every node should be `Ready`, and every pod `Running` or `Completed`:

```bash
juju ssh <control-plane-unit> -- sudo k8s kubectl get nodes
juju ssh <control-plane-unit> -- sudo k8s kubectl get pods -A
```

Every control-plane node should be listed and the cluster should be `Ready`:

```bash
juju ssh <control-plane-unit> -- sudo k8s status
```

The datastore should be healthy. The API server's `etcd` checks should
report `ok`:

```bash
juju ssh <control-plane-unit> -- "sudo k8s kubectl get --raw='/readyz?verbose'"
```

For a closer look at the datastore members, see the
[etcd reference][etcd-reference].

(upgrade-base-workers-in-place)=

## Upgrade workers in place

Upgrade the machines of a `k8s-worker` application one at a time, following
the steps in this section for each machine. When every machine of the
application runs the new Ubuntu release,
{ref}`refresh the application <upgrade-base-refresh>`.

If your model has several worker applications, repeat this for each one.
The control-plane machines use the same steps, see
{ref}`Upgrade control-plane units in place <upgrade-base-control-plane>`.

(upgrade-base-machine)=

### What happens during an in-place upgrade

Each charm publishes a separate build for each Ubuntu release. Units
deployed on the old release run the build for that release, which can't run
on the new one. As a result:

- Juju refuses to prepare the machine unless you add `--force`.
- After a machine is upgraded, the charm on that unit stops working and the
  unit shows an `error` status. The {{product}} services on the machine,
  including the Kubernetes API server, kubelet and the datastore, keep
  running.
- The charm works again after you refresh the application to its build for
  the new release. You can only do this after **every** machine of that
  application runs the new release.

Until an application is refreshed, Juju can't manage its upgraded units.
During that time, don't change charm configuration, integrations or the
number of units.

Each machine can take 30 minutes or longer. Most of that time is spent in
`do-release-upgrade`.

### Find the machine and node

The commands below use these values. Take them from `juju status`:

- `<machine-id>`: the number in the `Machine` column.
- `<unit-name>`: the unit on that machine, such as `k8s-worker/0`.

The node name is shown in the `NAME` column. Match the machine's address from
`juju status` to the `INTERNAL-IP` column:

```bash
juju ssh <control-plane-unit> -- sudo k8s kubectl get nodes -o wide
```

### Drain the node

The charms don't drain nodes during a base upgrade. Drain the node first, so
its workloads move to other nodes before the machine restarts:

```bash
juju ssh <control-plane-unit> -- sudo k8s kubectl drain <node-name>
```

If the node runs pods that `kubectl drain` doesn't evict by default, the
command cordons the node, stops with an error and evicts nothing. Add the
option that the error names and run the command again:

- `cannot delete DaemonSet-managed Pods`: add `--ignore-daemonsets` to leave
  DaemonSet pods on the node. They can't move to another node, and they start
  again when the machine restarts. With the default Cilium network, every
  node runs DaemonSet pods.
- `cannot delete Pods with local storage`: add `--delete-emptydir-data` to
  evict pods with `emptyDir` volumes, such as the local storage controller.
  The data in those volumes is deleted, as it is whenever such a pod is
  evicted.

For example, with both options:

```bash
juju ssh <control-plane-unit> -- sudo k8s kubectl drain <node-name> \
  --ignore-daemonsets --delete-emptydir-data
```

### Install the pending updates

The release upgrade only starts when all updates for the current release are
installed. Open a shell on the machine:

```bash
juju ssh <machine-id>
```

On the machine, install the updates and restart:

```bash
sudo apt update
sudo apt full-upgrade
sudo reboot
```

Wait until `juju status` shows the machine as `started` again.

### Prepare the machine

Pass the new base:

```bash
juju upgrade-machine <machine-id> prepare ubuntu@24.04 --force
```

Before it starts, Juju checks that every charm on the machine supports the
new base. The deployed build of the charm doesn't, so without `--force` Juju
stops with an error like this:

```text
ERROR charm "k8s-worker" does not support ubuntu@24.04/stable, force not used
```

The `--force` option skips this check. The charm is moved to its build for
the new release later, when you refresh the application.

### Upgrade the Ubuntu release

Open a shell on the machine and start the release upgrade:

```bash
juju ssh <machine-id>
sudo do-release-upgrade
```

Answer the prompts:

- When asked about a configuration file that was changed on the machine,
  keep the installed version, which is the default answer.
- At the end, confirm the restart.

If your SSH connection drops, the upgrade keeps running. Connect again with
`juju ssh <machine-id>` and run `sudo screen -x` to return to it.

When `juju status` shows the machine as `started` again, check the release:

```bash
juju ssh <machine-id> -- lsb_release -cs
```

The output should be the code name of the new release, for example `noble`
for Ubuntu 24.04 LTS.

### Complete the upgrade in Juju

```bash
juju upgrade-machine <machine-id> complete
```

The `complete` command waits for the unit's `post-series-upgrade` hook. That
hook fails, because the charm's build for the old release can't run on the
new one. The unit shows `hook failed: "post-series-upgrade"`, and
`juju debug-log` shows `ModuleNotFoundError`.

In a second terminal, mark the failed hook as resolved without running it
again:

```bash
juju resolve --no-retry <unit-name>
```

The `complete` command then finishes. The charm has no work to do in this
hook, so skipping it is safe.

```{note}
Use `juju resolve` only for the `post-series-upgrade` hook. Later hooks on
this unit may also fail until you refresh the application. Leave them; the
refresh resolves them.
```

### Return the node to service

```bash
juju ssh <control-plane-unit> -- sudo k8s kubectl uncordon <node-name>
```

Then {ref}`check the cluster health <upgrade-base-health>`. The node should
be `Ready` and show the new release in the `OS-IMAGE` column of
`kubectl get nodes -o wide`, for example `Ubuntu 24.04`. `juju status` still
shows the unit in `error` until you refresh the application.

Repeat these steps for the next machine of the application.

(upgrade-base-refresh)=

### Refresh the application

When every machine of the application shows the new base in the `Base`
column of `juju status`, refresh the application on its current channel to
the build for the new release:

```bash
juju refresh <application> --channel 1.35/stable --base ubuntu@24.04 \
  --force-units --force-base
```

| Option | Purpose |
|---|---|
| `--base ubuntu@24.04` | Selects the charm's build for the new release |
| `--force-units` | Refreshes units that are in `error` |
| `--force-base` | Allows the refresh while Juju still records the application's old base |

The refresh also sets the application's base to the new one. You can't use
`juju set-application-base` for this, because it rejects a base that the
deployed build doesn't support.

After the refresh, every unit should return to `active`/`idle` without any
further action. The `k8s` leader may show `Waiting to bootstrap k8s snap` for
a few minutes after the refresh. This clears by itself, so don't run any
action to fix it.

A worker application that you deployed on the new release to replace the old
workers already runs the right build and doesn't need this refresh.

(upgrade-base-replace-workers)=

## Replace workers with a new application

This method adds a new worker application on the new Ubuntu release next to
the old one. The steps use `k8s-worker` for the old application and
`k8s-worker-noble` for the new one.

(upgrade-base-before-replace)=

### Before you replace workers

Removing the old application deletes its machines. Check what depends on
them first:

- **Data on the node**: volumes from the `csi-rawfile-default` storage class
  (created by the `k8s` charm's `local-storage-enabled` option, on by
  default) and `hostPath` volumes are stored on the node's disk. They are
  deleted with the machine, and pods that use them stay `Pending`. Move this
  data first, or upgrade the workers that hold it in place.
- **Node-specific settings**: labels and taints added with `kubectl`, and
  pods pinned to a node name, don't carry over to the new nodes. Labels and
  taints set with the charm's `node-labels` and `bootstrap-node-taints`
  options carry over when you copy the configuration.
- **Addresses**: the new nodes have new IP addresses. Update anything that
  uses the old ones, such as NodePort clients, load balancers, firewall rules
  and DNS records.
- **Application name**: the new application has a different name. Update
  scripts, bundles and Terraform plans that use the old name. Metrics from
  the new nodes carry the new name in the `juju_application` label.
- **Subordinate charms**: a subordinate on the old application, such as
  `opentelemetry-collector`, can't be integrated with the new application,
  because each of its revisions supports one Ubuntu release. Deploy a new
  application of the subordinate on the new release for the new workers.
- **Disruption budgets**: a `PodDisruptionBudget` that allows no disruption
  blocks the drain.

To list the pods on the old nodes and the disruption budgets:

```bash
juju ssh <control-plane-unit> -- sudo k8s kubectl get pods -A -o wide \
  --field-selector spec.nodeName=<node-name>
juju ssh <control-plane-unit> -- sudo k8s kubectl get pdb -A
```

### Deploy the new worker application

List the options set on the old application. Options you have changed show
`source: user`:

```bash
juju config k8s-worker
```

Save those options in a file named `worker-config.yaml`, using the new
application's name as the top-level key:

```yaml
k8s-worker-noble:
  node-labels: "<labels>"
```

Check the constraints of the old application, so you can give the new
machines the same resources:

```bash
juju constraints k8s-worker
```

Deploy the new application on the new base from the same channel, with the
same number of units:

```bash
juju deploy k8s-worker k8s-worker-noble --channel 1.35/stable \
  --base ubuntu@24.04 -n <units> --constraints "<constraints>" \
  --config ./worker-config.yaml
```

Integrate it with the control plane, as for the old application. The
`cluster` integration joins the new nodes to the cluster, and `containerd`
passes them the control plane's containerd settings, such as registries:

```bash
juju integrate k8s k8s-worker-noble:cluster
juju integrate k8s k8s-worker-noble:containerd
```

The `cos-tokens` integration gives the new nodes the credentials that the
observability agent uses to collect their Kubernetes metrics. Add it if the
old application has it, or if you use COS:

```bash
juju integrate k8s k8s-worker-noble:cos-tokens
```

Check the integrations of the old application with `juju status --relations`,
and add any others to the new one. For a subordinate charm, deploy a copy on
the new base and integrate it with the new application, for example:

```bash
juju deploy opentelemetry-collector otelcol-noble --channel 2/stable \
  --base ubuntu@24.04
juju integrate otelcol-noble:cos-agent k8s-worker-noble:cos-agent
```

Wait until every unit of the new application is `active`/`idle`. The charm
labels each node with its application, so you can see the new nodes join:

```bash
juju ssh <control-plane-unit> -- sudo k8s kubectl get nodes -L juju-application
```

The new nodes should be `Ready` and show `k8s-worker-noble`.

### Move the workloads

Cordon all the old nodes first, so evicted pods can't move to another old
node, then drain them:

```bash
juju ssh <control-plane-unit> -- sudo k8s kubectl cordon -l juju-application=k8s-worker
juju ssh <control-plane-unit> -- sudo k8s kubectl drain -l juju-application=k8s-worker
```

If the drain stops with an error, add the option that the error names and
run the drain again:

- `cannot delete DaemonSet-managed Pods`: add `--ignore-daemonsets` to leave
  DaemonSet pods, such as Cilium, on the old nodes. They are removed with the
  old machines, and the new nodes already run their own copies.
- `cannot delete Pods with local storage`: add `--delete-emptydir-data` to
  evict pods with `emptyDir` volumes, such as the local storage controller.
  The data in those volumes is deleted, as it is whenever such a pod is
  evicted.

For example, with both options:

```bash
juju ssh <control-plane-unit> -- sudo k8s kubectl drain -l juju-application=k8s-worker \
  --ignore-daemonsets --delete-emptydir-data
```

Check that no pods are `Pending`:

```bash
juju ssh <control-plane-unit> -- sudo k8s kubectl get pods -A -o wide \
  --field-selector status.phase=Pending
```

### Remove the old application

```bash
juju remove-application k8s-worker
```

The `k8s` charm removes the old nodes from the cluster, and Juju releases
their machines. Always drain first: removing an application doesn't drain its
nodes, so their pods would stop without warning.

When `juju status` no longer lists the old application, check that none of
its nodes are left in the cluster:

```bash
juju ssh <control-plane-unit> -- sudo k8s kubectl get nodes -l juju-application=k8s-worker
```

The command should return no nodes. A node that is still listed, usually as
`NotReady,SchedulingDisabled`, was not removed by the charm. Remove it from
the cluster:

```bash
juju ssh <control-plane-unit> -- sudo k8s remove-node <node-name> --force
```

Remove the old subordinate applications that are no longer integrated with
anything, for example:

```bash
juju remove-application opentelemetry-collector
```

Use the new application name in later commands, for example when you
[upgrade {{product}}][minor-upgrades].

(upgrade-base-control-plane)=

## Upgrade control-plane units in place

Upgrade the `k8s` machines one at a time with the
{ref}`same steps as the workers <upgrade-base-machine>`, with these
differences:

- In `juju status`, the leader unit is marked with `*`. Upgrade its machine
  last.
- For `<control-plane-unit>`, use a `k8s` unit on a different machine from
  the one you upgrade.
- {ref}`Check the cluster health <upgrade-base-health>` before each machine.
  Every control-plane node should be listed in `k8s status` and the `etcd`
  checks should report `ok`.

When every `k8s` machine runs the new release,
{ref}`refresh <upgrade-base-refresh>` the `k8s` application.

## Verify the base upgrade

```bash
juju status
juju ssh <control-plane-unit> -- sudo k8s kubectl get nodes -o wide
juju ssh <control-plane-unit> -- sudo k8s kubectl get pods -A
```

Check that:

- Every machine shows the new base in the `Base` column.
- Every unit is `active`/`idle`.
- Every node is `Ready` and shows the new release in the `OS-IMAGE` column.
- Every pod is `Running` or `Completed`.

To check the cluster further, run a [cluster validation][cluster-validation].

You can now upgrade {{product}} with the [minor upgrade steps][minor-upgrades].

## Troubleshooting

**`do-release-upgrade` failed.** Read the upgrade logs on the machine:

```bash
juju ssh <machine-id> -- sudo tail -30 /var/log/dist-upgrade/main.log
juju ssh <machine-id> -- sudo tail -30 /var/log/dist-upgrade/term.log
```

**`do-release-upgrade` doesn't find the new release.** Check that
`/etc/update-manager/release-upgrades` on the machine sets `Prompt=lts`:

```bash
juju ssh <machine-id> -- grep '^Prompt' /etc/update-manager/release-upgrades
```

**`juju upgrade-machine complete` doesn't return.** It is waiting for the
failed `post-series-upgrade` hook. Run `juju resolve --no-retry <unit-name>`.

**`juju refresh` fails with `base "ubuntu@22.04" not supported by charm`.**
Check that every machine of the application runs the new release, then run
the refresh with all three options shown above.

**A unit stays in `error` after the refresh.** Check in `juju status` that
the `Rev` column changed, then look for errors with
`juju debug-log --include <unit-name>`.

**A subordinate can't be integrated with the new worker application.** Juju
reports `subordinate must support principal application's base`. Deploy a
new application of the subordinate on the new release and integrate that one
instead.

**Pods stay `Pending` after the drain.** Run
`juju ssh <control-plane-unit> -- sudo k8s kubectl describe pod <pod-name> -n <namespace>`.
The message `didn't match PersistentVolume's node affinity` means the pod's
volume is stored on an old node; see
{ref}`Before you replace workers <upgrade-base-before-replace>`.

<!-- LINKS -->

[minor-upgrades]: ./upgrade.md#minor-upgrades
[backup-restore]: ../../snap/howto/backup-restore
[cluster-validation]: ./validate
[etcd-reference]: ../../snap/reference/etcd
