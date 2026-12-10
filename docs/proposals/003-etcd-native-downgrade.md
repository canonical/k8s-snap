<!--
To start a new proposal, create a copy of this template on this directory and
fill out the sections below.
-->

# Proposal information

<!-- Index number -->
- **Index**: 003

<!-- Status -->
- **Status**: **DRAFTING** <!-- **DRAFTING**/**ACCEPTED**/**REJECTED** -->

<!-- Short description for the feature -->
- **Name**: Safe etcd downgrades via etcd's native downgrade flow

<!-- Owner name and github handle -->
- **Owner**: TBD / <!-- [@name](https://github.com/name) -->

# Proposal Details

## Summary
<!--
In a short paragraph, explain what the proposal is about and what problem
it is attempting to solve.
-->

etcd persists a cluster version in its backend. Once a cluster has run on a
newer etcd minor, an older etcd binary **refuses to start** against it (etcd
panics with `invalid downgrade; server version is lower than determined cluster
version`). The next such boundary is etcd v3.6 → v3.7, expected in 1.38: 1.37
stays on etcd 3.6.x (the v3.7.1 bump was reverted in
[#2848](https://github.com/canonical/k8s-snap/pull/2848); see
[Release targeting and ownership](#release-targeting-and-ownership)). The panic
breaks `snap refresh` channel downgrades (e.g. `1.38-classic/stable` →
`1.37-classic/stable`), `snap revert`, and the automatic revert (undo) after a
failed upgrade.

This proposal combines snapd-owned timing with k8sd-owned cluster logic in
three layers:

1. **Prevent** — the snap `pre-refresh` hook drives etcd's **native downgrade
   flow** (`DowngradeValidate` + `DowngradeEnable`) while the old etcd is still
   running and serving, so the data dir is migrated in place and the older
   binary starts cleanly after the binary swap. Covers
   `snap refresh --channel=<lower>` from a revision that contains the hook.
2. **Recover** — on start, k8sd detects a data dir written by a newer etcd than
   the bundled one, runs a compatible newer etcd binary, completes the native
   downgrade flow, and only then lets the bundled etcd start. The newer binary
   comes from a **rescue stash** in `$SNAP_COMMON`, written by the newer
   revision's `post-refresh` hook before its etcd ever starts (and by k8sd on
   start for nodes that never ran that hook, such as fresh installs), because
   snapd does not keep the newer revision on every path (the undo of a failed
   refresh deletes it); still-installed revisions are the second source.
   Covers `snap revert`, a source revision without the hook and the
   aborted-upgrade undo.
3. **Restore** — the 1.37 `pre-refresh` hook takes a per-node etcd snapshot
   before a refresh that crosses an etcd minor boundary. It is the last resort
   when layers 1 and 2 cannot run and **loses writes made since the snapshot**.

Layers 1 and 2 preserve all data; layer 3 does not. Two smaller pieces
support them: a **wrapper guard** that replaces the opaque panic loop with a
precise message, and a **cancel** step for the upgrade direction (an enabled
downgrade pins the cluster version at the older minor until it is cancelled;
the cancel runs from the older revision's `pre-refresh` hook and from a k8sd
start-up task, and `k8s x-etcd cancel-downgrade` is the manual escape hatch).

## Rationale
<!--
This section COULD be as short or as long as needed. In the appropriate amount
of detail, you SHOULD explain how this proposal improves k8s-snap, what is the
problem it is trying to solve and how this makes the user experience better.

You can do this by describing user scenarios, and how this feature helps them.
You can also provide examples of how this feature may be used.
-->

### Why the downgrade breaks

etcd persists a cluster version in its backend. When all members run 3.7, the
version monitor sets the cluster version to 3.7
([server/etcdserver/version/monitor.go](https://github.com/etcd-io/etcd/blob/5e7fd0de9a57db03ecc11794dc40403a734c07bb/server/etcdserver/version/monitor.go)).
At startup, every member validates its own binary version against the persisted
cluster version via `MustDetectDowngrade`
([server/etcdserver/version/downgrade.go](https://github.com/etcd-io/etcd/blob/5e7fd0de9a57db03ecc11794dc40403a734c07bb/server/etcdserver/version/downgrade.go),
called from
[server/etcdserver/api/membership/cluster.go](https://github.com/etcd-io/etcd/blob/5e7fd0de9a57db03ecc11794dc40403a734c07bb/server/etcdserver/api/membership/cluster.go)):

```go
// if the cluster disables downgrade, check local version against determined cluster version.
if cv != nil && sv.LessThan(*cv) {
    lg.Panic("invalid downgrade; server version is lower than determined cluster version", ...)
}
```

So after a snap downgrade to a revision bundling an older etcd minor, etcd
**panics on every startup** — unless the cluster was explicitly prepared for
downgrade. This is the failure observed in
`test_version_downgrades_with_rollback`
([tests/integration/tests/test_version_upgrades.py](https://github.com/canonical/k8s-snap/blob/4c8a5437d887316d82309829eee723d40a18ab22/tests/integration/tests/test_version_upgrades.py))
when 1.37 still carried etcd 3.7.1, i.e. across what was then the 1.36/1.37
boundary. The same failure occurs at the 1.37/1.38 boundary unless this
proposal lands first.

The older binary can fail even earlier than that panic. etcd 3.6 validates the
backend's storage version at bootstrap and rejects a newer one
(`schema.Validate`: "version 3.7 is not supported"; 3.6.17 has no `V3_7` entry
in `schemaChanges`). A start therefore needs **both** the cluster version and
the storage version to be at or below the bundled binary's minor, and the
design (wrapper guard, recovery, downgrade preparation) keys on both. The
cluster version lifts once every member reports the newer version, which on a
single-node cluster is immediately: there is no canary window there.

### Release targeting and ownership

- `release-1.36`, `release-1.37` and `main` are on etcd v3.6.17 at their
  current heads
  ([#3239](https://github.com/canonical/k8s-snap/pull/3239),
  [#3240](https://github.com/canonical/k8s-snap/pull/3240)); the v3.7.1 bump
  was reverted ([#2848](https://github.com/canonical/k8s-snap/pull/2848)).
  1.36 → 1.37 therefore crosses **no** etcd minor boundary for the current
  heads (see the 1.37 window below). The first boundary is **1.37 → 1.38**
  (etcd 3.6 → 3.7), and the examples in this document use those tracks. If
  the release decision changes, only the track names and the rollout table
  change.
- Skipping minor versions is unsupported (upstream version skew policy, see the
  [upgrade how-to](../canonicalk8s/snap/howto/upgrades.md)), so a node always
  goes 1.36 → 1.37 → 1.38. 1.37 is therefore both the **source** of the
  upgrade and the **target** of a downgrade.
- **What ships where.** This is the one authoritative list; the rollout,
  sequencing and compatibility sections refer to it.

  | Repository | Artifact | 1.37 (source of the upgrade, target of a downgrade) | 1.38 (target of the upgrade, source of a downgrade) |
  |------------|----------|------|------|
  | k8sd | `k8s x-etcd` commands: `prepare-downgrade` (all rows, including the cancel), `cancel-downgrade`, `prestart-check`, `preupgrade-snapshot`, `stash-rescue-binary` | the whole set (the hook that runs on a 1.37 → 1.38 refresh is 1.37's) | the whole set |
  | k8sd | layer 2 recovery: synchronous precheck, recovery, periodic re-check | yes | yes |
  | k8sd | start-up cancel task: `last-bundled-minor` written on every start, cancel paths 3 and 4, pending-arm marker and override clearing | yes | yes |
  | k8sd | k8sd-start stash step and retention | no | yes |
  | k8s-snap hooks | `pre-refresh`: `prepare-downgrade`, `preupgrade-snapshot` | yes | yes |
  | k8s-snap hooks | `post-refresh`: `stash-rescue-binary` | no | yes (the stash must come from the 3.7 revision) |
  | k8s-snap wrapper and `lib.sh` | rewritten `prestart-check` guard; `K8S_ETCD_BINARY` override (honoured for etcd only, the guard is skipped in the wrapper) | yes (runs on every 1.38 → 1.37 revert or undo) | yes |
  | snapcraft | `etcdutl` primed next to `etcd` with the same LIEF interpreter and `RPATH` patch | yes (layer 3 restores on a node stranded on 1.37) | yes |
  | snapcraft | etcd 3.7 (a bump after 1.38.0-rc.1) | no, stays on 3.6.x | yes |

- **Who runs what, from which revision.**

  | Hook / process | Runs from revision | What it does |
  |----------------|--------------------|--------------|
  | `pre-refresh` hook | the **old** (source) revision, before the swap and while its etcd serves | `prepare-downgrade` (cancel on an upward crossing, preparation on a downgrade), `preupgrade-snapshot`, writes the pending-arm marker |
  | `post-refresh` hook | the **new** (target) revision, before its services start | `stash-rescue-binary` |
  | etcd wrapper | the revision that starts etcd (after a swap, revert or undo) | `prestart-check` guard, `K8S_ETCD_BINARY` override |
  | k8sd `onStart` | the revision that starts after a swap, revert or undo | recovery precheck and recovery, stash step, cancel task, marker and override clearing |
  | `configure` hook | the revision that is installed, refreshed to or reverted to | unchanged; takes no part in downgrade preparation |
  | snapd undo of a failed refresh | restarts the old revision's services, then deletes the new revision; runs no refresh hooks | covered by k8sd start (layer 2) |
  | `snap revert` | the revert target; runs no pre/post-refresh hooks but runs `configure` | covered by k8sd start (layer 2) |

- Release gates:
  - **1.37 window.** `release-1.37` pinned etcd v3.7.1 from 2026-09-03
    (`57c9f7d8`) to 2026-09-28 (`0a4e1931`). Any 1.37 revision W published in
    that window has storage version 3.7, and refreshing it to current 1.37 N
    (etcd 3.6.17) crosses 3.7 → 3.6 *inside* the track. N's layer 2 covers
    this through the second binary source while W is still installed
    (`refresh.retain` defaults to 2 on classic); it is uncovered once W has
    been pruned. Whether any such revision reached users is **unverified**
    (needs the store's revision history).
  - **1.37 is already published** to beta/candidate (rev 6193, v1.37.1) and
    edge (rev 6262, v1.37.4) without layer 2. The requirement is therefore
    "before 1.37 stable", with explicit minimum revisions in the release
    notes. `snap revert` returns to the exact revision the node upgraded
    from, so the minimum-revision rule also constrains the **upgrade
    source**, not only the downgrade target.
  - **1.38 does not ship etcd 3.7 yet.** The published 1.38.0-rc.1 (rev 6264)
    bundles etcd v3.6.17. "1.38 ships etcd 3.7" needs a minor bump after rc.1,
    and the boundary CI cannot run until a snap with etcd 3.7 exists. This is
    a release gate for the whole proposal.
  - **The k8sd cancel task and the persisted-minor file are release gates.**
    After `snap revert` of a node to 1.37 and a `snap revert` back to 1.38,
    no refresh hooks run, so the task (which needs 1.37's k8sd to have
    written `last-bundled-minor`) is the only cancel path. It ships with the
    1.38 etcd bump.

- Ownership: snapd owns *when* binaries swap and the hook window; k8sd owns the
  cluster logic (etcd client, downgrade protocol, recovery on start). Hooks stay
  thin and call local-only `k8s x-etcd …` commands, never the k8sd API socket.

### The native etcd downgrade flow (no data loss)

This proposal implements the **official upstream downgrade procedure**,
[Downgrade etcd from v3.7 to v3.6](https://etcd.io/docs/v3.7/downgrades/downgrade_3_7/),
automated for the snap. The upstream procedure is:

1. Verify the cluster is healthy (`etcdctl endpoint health`).
2. Take a snapshot backup as a disaster-recovery safety net (not part of the
   downgrade itself).
3. `etcdctl downgrade validate 3.6` — succeeds iff the target is exactly one
   minor below the current cluster version
   ([server/etcdserver/version/version.go](https://github.com/etcd-io/etcd/blob/5e7fd0de9a57db03ecc11794dc40403a734c07bb/server/etcdserver/version/version.go)).
4. `etcdctl downgrade enable 3.6` — writes `DowngradeInfo` through raft, sets
   the cluster version to 3.6, and the version monitor migrates the storage
   version back to 3.6. Upstream requires confirming **all members' storage
   version** report 3.6 (`etcdctl endpoint status`) before stopping any
   member. The 3.6↔3.7 schema change list is empty
   ([server/storage/schema/schema.go](https://github.com/etcd-io/etcd/blob/5e7fd0de9a57db03ecc11794dc40403a734c07bb/server/storage/schema/schema.go),
   `schemaChanges[V3_7] = {}`), and no 3.7-annotated field exists on
   `InternalRaftRequest` (the only 3.7 proto annotation is on
   `RangeStreamResponse`, an RPC *response* that never enters the WAL), so the
   WAL minimal-version gate
   ([server/storage/wal/version.go](https://github.com/etcd-io/etcd/blob/5e7fd0de9a57db03ecc11794dc40403a734c07bb/server/storage/wal/version.go))
   passes in practice.
5. Restart members one at a time on the v3.6 binary with identical
   configuration, leader last (`etcdctl move-leader` away from the leader
   first). With `DowngradeInfo.Enabled` set, `MustDetectDowngrade` passes and
   the member serves normally.
6. When all members run 3.6, `CancelDowngradeIfNeeded` completes the downgrade
   automatically (`DOWNGRADE ENABLED` resets to false).

All data is preserved — this is an in-place, quorum-driven version transition,
not a restore. Mixed-version operation is supported during the transition; the
cluster speaks the protocol of the lowest member version once the downgrade is
enabled.

The reverse direction needs an explicit step: an enabled downgrade pins the
cluster version at its target even when every member runs the newer binary,
so aborting a downgrade, or re-upgrading after one, needs an explicit
`downgrade cancel` (upstream's rollback procedure does the same). When and
how this proposal cancels is specified in
[Cancelling an enabled downgrade](#cancelling-an-enabled-downgrade).

### Why the `pre-refresh` hook is the right interception point

Snapd refresh task order: `prepare-snap` → `mount-snap` → **`pre-refresh` hook →
`stop-snap-services`** → `link-snap` (binary swap) → `post-refresh` →
`start-snap-services` → `configure`
([overlord/snapstate/snap.go](https://github.com/canonical/snapd/blob/bca4970a/overlord/snapstate/snap.go)).

The `pre-refresh` hook is the **only** hook that runs *before* the binary swap
*while the old etcd is still serving* — exactly the window in which the Downgrade
API can be driven. Two verified-but-non-obvious properties of that window shape
the implementation:

1. **The hook executes from the OLD revision.** `SetupPreRefreshHook` sets no
   revision ([canonical/snapd hooks.go](https://github.com/canonical/snapd/blob/bca4970a/overlord/hookstate/hooks.go)),
   and snapd's own spread test records `pre-refresh at revision x1` (the source
   revision) on an x1→x2 refresh. This inverts what matters for rollout: the
   mechanism must ship in the **source** track (see Backwards compatibility).
2. **The target revision is already mounted.** `mount-snap` precedes the hook in
   the chain, so the hook (running as the old revision) can read the target's
   `bom.json` from `/snap/k8s/<new-rev>/bom.json` after discovering the revision
   (see Implementation notes).

The hook delegates to a hidden k8sd command, following the established pattern
(`k8s x-snapd-config disable` in
[snap/hooks/pre-refresh](https://github.com/canonical/k8s-snap/blob/4c8a5437d887316d82309829eee723d40a18ab22/snap/hooks/pre-refresh)).
Crucially, the command uses **only local files and the etcd client** — never the
k8sd API socket — because k8sd cannot be relied upon in hook context (precedent:
the `post-refresh` lock-file comment in
[snap/hooks/post-refresh](https://github.com/canonical/k8s-snap/blob/4c8a5437d887316d82309829eee723d40a18ab22/snap/hooks/post-refresh)).

### Why k8sd also recovers on start

The hook cannot cover every path: `snap revert` and the undo of a failed refresh
run no refresh hooks (`snap revert` does run the target revision's `configure`
hook, but that hook cannot tell it is part of a rollback), and a downgrade from
a revision that predates the hook never runs it. For those paths the revision
that *starts after the swap* has to repair the node. That is the revision being
downgraded **to**, so layer 2 must ship in 1.37 for a 1.38 → 1.37 downgrade.

Layer 2 cannot depend on snapd keeping the newer revision. The undo of a
refresh deletes the new revision (undoing `mount-snap` removes its files) and
restarts the OLD revision's services before that removal, so the 1.37 k8sd may
find `/snap/k8s/<new-rev>/bin/etcd` and then lose it mid-recovery, or find
nothing. `refresh.retain` pruning, and the discard of revisions after
`current` on the next refresh following a revert, have the same effect. The
newer revision therefore stashes its own etcd binary:

- the newer revision's `post-refresh` hook (it runs before
  `start-snap-services`, so before that revision's etcd has ever started) runs
  the local-only `k8s x-etcd stash-rescue-binary`;
- it copies `$SNAP/bin/etcd` plus a small JSON file (etcd version, snap
  revision, base such as `core22`, interpreter path, `OPENSSL_MODULES`) into
  `$SNAP_COMMON/var/lib/etcd-rescue/<major.minor>/<rev>/`;
- `post-refresh` does not run for installs and joins, so a node installed or
  joined on 1.38 would have no stash although its etcd 3.7 runs and moves the
  cluster version. k8sd therefore runs the same stash step on start, and
  before it first starts etcd on bootstrap or join, whenever the bundled etcd
  minor is higher than every stashed minor. k8sd start is also the retention
  owner (see Configuration Changes). The stash lives in a per-revision
  directory `<major.minor>/<rev>/` and an atomic symlink swap (`rename` of a
  symlink) makes it current; the old directory is removed afterwards, so a
  second stash of the same minor (every 1.38 patch refresh) does not fail.
  Writes and pruning are serialized with recovery inside k8sd, so a prune
  never races a running helper; the hook writes while k8sd is stopped.

Recovery gates etcd in the k8sd start path instead of racing it:

1. A **synchronous, bounded precheck** runs before `ensureRunningServices`
   (bbolt open timeout of about 0.5 s, so it cannot hang `OnStart`; a
   precheck error never fails `OnStart`). It skips worker nodes, non-etcd
   datastores and nodes that are not initialized (no etcd data dir). It
   decides "etcd is running" from the **bbolt file lock**, not from unit state
   (the unit is active while the wrapper runs the guard and flaps when the
   guard exits 1): an open timeout means another process holds the exclusive
   lock, i.e. a running etcd, so the member is not stranded. Otherwise it
   reads the etcd **storage version and cluster version from the local data
   dir** and the bundled etcd version from `bom.json`; if the bundled version
   is not lower than either, it does nothing (this also makes canary rollback
   a no-op: the cluster version never moved).
2. When recovery is needed, `ensureRunningServices` does **not** start
   `k8s.etcd`; recovery starts the bundled etcd itself when it is done. The
   recovery runs asynchronously (a goroutine with a bounded context), so
   `OnStart` stays fast.
3. The precheck is not a once-per-start check: it is repeated on etcd unit
   failure and periodically while the etcd lock is free and the data dir is
   newer than the bundled etcd, with bounded retries. Unit failures stop
   arriving once the unit is in its start limit (about five within a second),
   so the periodic part carries the load.

The recovery:

1. requires a single-minor gap, otherwise fails with "restore from a snapshot
   instead";
2. finds an etcd binary with the **same major.minor** as
   `max(storage version, cluster version)`: the rescue stash first (the
   `current` symlink of that minor), installed
   snap revisions (`/snap/k8s/<rev>/bin/etcd`, revisions matching
   `^x?[0-9]+$`) second. Using the storage version alone would pick the
   bundled binary in the window where the cluster version has lifted to 3.7
   but the storage version has not migrated yet;
3. stops the failing etcd unit (without `--disable`; the stop can conflict
   with the in-progress revert/undo change, so it retries with backoff or
   drives systemd directly), checks via the bbolt lock that no other etcd
   holds the data dir, and starts the helper by executing the **current
   revision's etcd wrapper** with a binary override (`K8S_ETCD_BINARY`; the
   wrapper skips the guard for it), so argument assembly, env files and
   ulimit are identical by construction. The helper runs with the stash's own
   base and `OPENSSL_MODULES`, which k8sd exports into the wrapper's
   environment and which the wrapper must not override. k8sd watches the
   child process: a flag-parse failure
   (e.g. an operator extra argument that the newer etcd rejects) is a fast,
   clear failure, not a hang. It then waits for the member to be healthy and
   runs the same state-based flow as layer 1: read cluster version and
   downgrade info, call validate/enable only when they apply, then wait for
   the **local** cluster version and storage version to both reach the
   target;
4. stops the helper (SIGTERM, `MoveLeader` first if it is the leader) and
   starts the bundled etcd. The guard's repeated exit 1 has already put the
   unit into the systemd start limit (`Restart=on-failure`,
   `RestartUSec=100ms`, `StartLimitBurst=5` within 10 s), so this start is
   preceded by `systemctl reset-failed` (or retried after the interval); the
   `snap start` route can additionally conflict with the in-progress change,
   so it retries with backoff. When the start fails, the periodic re-check
   carries the load.

One deadline covers the whole recovery. On timeout the helper is stopped and
k8sd reports a clear status; it does not start the bundled etcd, which would
only fail the guard. The status points first at retrying (the periodic
precheck, or restarting k8sd) and only then at layer 3.

This automates the previously manual recovery ("re-upgrade, then downgrade via
the prepared path"): the member has to be *running* when the downgrade is
enabled, and the stashed newer binary provides that.

Known limits, to be closed by the tests listed under Testing:

- **Needs a rescue binary.** The stash (or, second, an installed revision with
  a matching etcd minor) must exist. Refreshes get it from the newer
  revision's `post-refresh` hook, installs and joins from k8sd start. A
  refresh whose `post-refresh` never ran never started that revision's etcd,
  so the cluster version did not move and there is nothing to recover. If the
  stash is missing or unusable, recovery fails → layer 3.
- **The helper runs with the stash binary's own base.** The binary's
  interpreter is pinned to `/snap/<base>/current/...` (core22 for the current
  build) and its `RPATH` points into the same base. The stash records the
  base, interpreter and `OPENSSL_MODULES` (core24 uses `ossl-modules`, not
  `ossl-modules-3`), and recovery checks that they exist and fails → layer 3
  otherwise. That the bases of the newer and the older revision match is an
  assumption that must be re-checked on every base change.
- **Needs a healthy quorum.** Validate and enable are raft writes; on an
  unhealthy cluster recovery hits the deadline, stops the helper and leaves
  the member stopped until a retry succeeds.
- **Strict confinement.** The helper is executed by k8sd, so it runs under
  k8sd's AppArmor profile and cgroup, not etcd's. snapd's base template
  allows executing other revisions (`/snap/k8s/** mrkix`), so executing an
  installed revision is permitted; executing the stash under `$SNAP_COMMON`
  is unverified. The strict branch is stale (no etcd), so this is untested end
  to end.
- **Cluster-wide effect from one node.** Enabling the downgrade is a
  cluster-wide raft write: one node's revert moves the cluster version down
  while other members may still run the newer binary. This is valid etcd
  behaviour but must be documented as a conscious choice.

### User scenarios

1. **Operator rollback after a failed 1.38 rollout.** `snap refresh
   --channel=1.37-classic/stable k8s` on each control plane node. The
   pre-refresh hook of the 1.38 revision prepares the etcd downgrade before
   snapd swaps binaries; etcd 3.6 starts cleanly and the cluster keeps all data
   written while on 1.38. (Layer 1)
2. **Nightly downgrade CI.** `test_version_downgrades_with_rollback` crosses
   the 1.37/1.38 boundary without special-casing.
3. **The aborted upgrade (auto-revert).** An operator upgrades 1.37 → 1.38;
   etcd 3.7 starts, but another service (or the `configure` hook) then fails,
   and snapd's **undo** path reverts the node to 1.37. The undo runs no
   refresh hooks (as with `snap revert`), so without mitigation the reverted
   node strands whenever the cluster version had already moved to 3.7
   (**always** on single-node clusters; on HA, when the aborted node was the
   last to upgrade). The undo also deletes the 1.38 revision, so recovery
   cannot rely on it. Mitigation, in order:
   1. k8sd's start-up recovery (layer 2) repairs the node using the rescue
      binary that the 1.38 `post-refresh` hook stashed before 1.38's etcd
      started. If the failure happened before that hook ran, 1.38's etcd
      never started and there is nothing to repair;
   2. otherwise the wrapper guard prints the cause and the recovery options,
      and the pre-upgrade snapshot (layer 3) is the way back, with data loss
      since the snapshot.
   This is the most likely real-world trigger of the panic.
4. **`snap revert` from 1.38 to 1.37.** No refresh hooks run. The cluster
   version is 3.7, the bundled etcd is 3.6. k8sd's start-up recovery
   (layer 2) runs the stashed 1.38 etcd (or the still-installed 1.38
   revision's), completes the downgrade, and starts etcd 3.6.
5. **Canary rollback.** The most common *intentional* downgrade: one node of
   an HA cluster is upgraded to 1.38 and rolled straight back. The cluster
   version never moved (all members must run 3.7 before cv lifts; a single
   node has no canary window because cv lifts immediately), so no
   preparation is needed — the decision matrix below explicitly no-ops this
   case instead of blocking it, and start-up recovery finds nothing to do.
6. **Re-upgrade after an aborted downgrade or a recovered revert.** A
   downgrade was enabled, some members are back on the newer binary, and the
   operator upgrades again (1.37 → 1.38), or reverts a node back to 1.38. The
   downgrade is still enabled and pins the cluster version at the older
   minor. On a refresh the hook that runs is the old revision's, so 1.37 must
   carry the cancel; after a `snap revert` no hook runs and 1.38's k8sd
   cancels from the bundled minor that 1.37's k8sd persisted. The paths and
   their preconditions are specified in
   [Cancelling an enabled downgrade](#cancelling-an-enabled-downgrade).
7. **Undone downgrade refresh.** A 1.38 → 1.37 refresh: the 1.38 hook
   enables the downgrade (cv drops to 3.6), then a later task of the same
   change fails and snapd undoes it, restarting 1.38. Without a further step
   all members run 3.7 with cv pinned at 3.6 and the 3.7 features off. The
   hook wrote a pending-arm marker; 1.38's k8sd finds a marker naming its own
   revision and cancels, and `k8s x-etcd cancel-downgrade` is the manual
   escape hatch.

## User facing changes
<!--
This section MUST describe any user-facing changes that this feature brings, if
any. If an API change is required, the affected endpoints MUST be mentioned. If
the output of any k8s command changes, the difference MUST be mentioned, with a
clear example of "before" and "after".
-->

- **Before**: `snap refresh --channel=1.37-classic/stable` from 1.38 leaves
  `k8s.etcd` crash-looping (`invalid downgrade; server version is lower than
  determined cluster version`); the cluster is down and manual disaster
  recovery is required.
- **After**: the refresh succeeds; etcd starts on the older version with all
  data intact. The `snap change` output shows the pre-refresh hook preparing
  the etcd downgrade.

- **`snap revert` / undo (new recovery)**: instead of a crash loop, k8sd
  completes the downgrade on start using the newer etcd binary that the newer
  revision stashed (or, second, one from an installed revision). The k8sd log
  shows the recovery steps. If no compatible binary exists or the recovery
  does not finish within its deadline, k8sd does not start the bundled etcd
  and reports a status that points first at retrying (restart k8sd, or the
  periodic re-check) and then at the pre-upgrade snapshot.

- **Pre-upgrade snapshot (new)**: before a refresh that crosses an etcd minor
  boundary (e.g. 1.37 → 1.38), the `pre-refresh` hook saves an etcd snapshot
  under `$SNAP_COMMON/var/lib/etcd-backup/`. It is per node (every control
  plane node takes its own) and is retaken on every run, so a retry after an
  aborted upgrade does not keep a stale one. Refreshes inside an etcd minor
  are unaffected. The snapshot is restored with an `etcdutl` that the snap
  ships next to `etcd`.

- **Wrapper guard (new)**: a node that strands after a failed 1.38 upgrade
  and cannot be recovered by k8sd gets a precise `k8s.etcd` startup error
  instead of an opaque panic loop. The wrapper reads the local etcd data dir
  offline and, when the bundled etcd is older than the stored storage
  version or cluster version, exits 1 with recovery instructions.

- **Rescue stash (new)**: the `post-refresh` hook of the newer revision, and
  k8sd on start for nodes that never ran that hook (installs, joins), copy the
  revision's etcd binary and a small JSON file to
  `$SNAP_COMMON/var/lib/etcd-rescue/<major.minor>/<rev>/` and swap a
  `current` symlink to it. This adds one etcd binary per retained etcd minor
  to `$SNAP_COMMON`.

- **Operator override (new)**: a documented setting read with `snapctl get`
  (`etcd.downgrade-preparation=skip:<target-rev>`; the key is proposed) turns
  downgrade-preparation failures into warnings that point to the restore
  layer, so a refresh away from a broken etcd 3.7 is not blocked by the very
  preparation that needs that etcd. The value names the target revision and
  is ignored for any other revision; k8sd clears it on the first start of a
  different revision.

- **Cancel and manual escape hatch (new)**: an enabled downgrade pins the
  cluster version at the older minor. The hooks and k8sd cancel it in the
  cases described under
  [Cancelling an enabled downgrade](#cancelling-an-enabled-downgrade), and
  `k8s x-etcd cancel-downgrade` clears it by hand when none of them can (for
  example a member that stays unreachable). The troubleshooting page names it.

Documentation notes: `snap refresh --channel=<lower track>` remains the
recommended downgrade path (zero downtime, the path CI exercises). `snap revert`
runs **no** pre/post-refresh hooks (refresh hooks are gated on `!Flags.Revert`)
but does run the target revision's `configure` hook, so across an etcd minor
boundary it relies on layer 2. It is documented as supported only once the
revert recovery tests listed under Testing pass; until then it stays
unsupported.

## Alternative solutions
<!--
This section SHOULD list any possible alternative solutions that have been or
should be considered. If required, add more details about why these alternative
solutions were discarded.
-->

1. **Snapshot before upgrade, restore on downgrade** (`etcdctl snapshot save` /
   `etcdutl snapshot restore`) as the *primary* downgrade mechanism.
   **Rejected as primary**: a restore rolls the datastore back to snapshot
   time — every write between snapshot and downgrade is lost, which is
   unacceptable for a downgrade path that operators use to recover from a bad
   rollout of a *higher* layer, not to rewind their data. **Adopted as layer 3**
   (last resort when layers 1 and 2 cannot run).
2. **Patch the bundled etcd to drop/soften the `MustDetectDowngrade` panic.**
   The schema for 3.6 and 3.7 is identical, so the panic is overly conservative
   for this pair. **Rejected**: patching out an upstream safety check is
   fragile across future etcd bumps, masks genuinely unsafe downgrades
   (e.g. 3.7 → 3.5), and diverges from upstream behavior that the native
   Downgrade API already handles correctly.
3. **Detect the downgrade in the etcd service wrapper**
   ([k8s/wrappers/services/etcd](https://github.com/canonical/k8s-snap/blob/4c8a5437d887316d82309829eee723d40a18ab22/k8s/wrappers/services/etcd))
   and remediate before `exec`. **Rejected** as the primary mechanism: at that
   point the old binary is already in place and the cluster version is already
   3.7; enabling the downgrade requires a *running* member, which no longer
   exists once members panic. Layer 2 solves this differently, by running a
   *newer* etcd binary from the rescue stash so a running member exists.
   The wrapper keeps only a fail-fast guard with a clear message.
4. **Do nothing; document that downgrades are unsupported.** **Rejected**:
   channel downgrades and rollbacks are a tested, advertised part of the
   release machinery (nightly downgrade tests, rollback segments).
5. **Keep etcd pinned at 3.6.x in 1.37.** **Adopted for 1.37** as release
   targeting (the 3.7.1 bump was reverted, #2848), but it is not a substitute
   for this mechanism: it only moves the first boundary to 1.38. 3.6.x keeps
   receiving patch updates (3.6.13 → 3.6.17 landed on `release-1.37`), and the
   mechanism must be in 1.37 (before 1.37 stable) before 1.38 ships etcd 3.7.
6. **Offline rewrite of the cluster version in the local bbolt backend.**
   **Deferred**: new tooling surface with its own risks; layer 2 reaches the
   same result with etcd's own downgrade flow whenever a newer etcd binary is
   available (rescue stash).
7. **Ship etcd 3.7 in 1.37 and patch the released 1.36 first** (so 1.36 carries
   the source-side pieces). **Not chosen**: it changes the released LTS and
   relies on users having taken the 1.36 patch before crossing to 1.37.
8. **Arm the downgrade from the `configure` hook before it fails
   (arm-before-fail).** **Rejected**: the `configure` hook runs on every
   `snap set`, on install, on every refresh including patch refreshes, and on
   revert. It cannot tell whether the refresh is failing or what the undo
   target is (`snapctl refresh --pending` is refused outside the
   `gate-auto-refresh` hook), so it could enable a downgrade on a healthy
   cluster for which no older binary will ever arrive. The rescue stash covers
   aborted upgrades instead.
9. **Rely on snapd retaining the newer revision for layer 2.** **Rejected**:
   the undo of a refresh deletes the new revision (and restarts the old
   revision's services before doing so), and `refresh.retain` pruning and
   revert-then-refresh discard revisions too. The rescue stash removes the
   dependency.

## Out of scope
<!--
This section MUST reference any work that is out of scope for this proposal.
Out of scope items are typically unknowns that we do not yet have a clear idea
of how to solve, so we explicitly do not tackle them until we have more
information.

This section is very useful to help guide the implementation details section
below, or serve as reference for future proposals.
-->

- **Revert/undo without a usable rescue binary.** Layer 2 needs an etcd binary
  with the same major.minor as `max(storage version, cluster version)`, from
  the rescue stash or an installed snap revision, that can run with its own
  base. When none exists (stash missing, base gone, stash step skipped by the
  operator override), the fallback is the wrapper guard message plus layer 3
  (restore).
- **Offline rewrite of the cluster version.** The panic gates on the member's
  *local* backend cluster version, which no offline tool can rewrite
  (`etcdutl` touches storage version, not cluster version). A bbolt-based
  rewriting tool is new surface and is not needed while layer 2 can run a
  newer etcd binary.
- **The restore procedure.** This proposal defines when the pre-upgrade
  snapshot is created and where it is stored, and ships the restore tool: the
  snap contains neither `etcdctl` nor `etcdutl` today, so `etcdutl` is primed
  next to `etcd`. How a cluster is restored from a snapshot (all members from
  one snapshot, revision bump, dqlite state) belongs to the backup and restore
  spec (KU267-02). Restoring is a manual, last-resort operator action and
  never part of the automatic flow.
- **Downgrades spanning more than one etcd minor version** (e.g. 1.37 →
  1.32). etcd's `allowedDowngradeVersion` only permits exactly one minor step;
  the matrix hard-fails such requests with a clear message.
- **Full refresh ordering across nodes.** snapd refreshes each node
  independently; we cannot serialize "all nodes validate, then all swap".
  The design tolerates this: every step decides from observed state (cluster
  version, downgrade info, local storage version), so a node that finds the
  downgrade already enabled resumes instead of failing, and the
  hook's leader-handoff avoids election churn. Tighter integration with the
  Upgrade CR / FeatureUpgrade machinery can be considered later.
- The legacy k8s-dqlite datastore (upgrades to 1.36+ are already blocked when
  k8s-dqlite data exists, see
  [snap/hooks/post-refresh](https://github.com/canonical/k8s-snap/blob/4c8a5437d887316d82309829eee723d40a18ab22/snap/hooks/post-refresh)).

## Open questions

Decisions that are still open; each is also marked where it is used.

1. **Override name.** The value format is decided
   (`skip:<target-rev>`, bound to a revision), the key
   `etcd.downgrade-preparation` is only proposed. Whether `snap set` of this
   key passes the existing `configure` hook is unverified.
2. **Snapshot failure on a healthy cluster** (quorum and leader reachable):
   block the refresh (the default here, because the restore point is the
   purpose of the step) or warn and continue. The throughput assumption that
   sizes the snapshot budget is to be measured.
3. **Stash failure policy:** fail `post-refresh` (the default here) or warn.
4. **Retention numbers:** 30 days for a pre-upgrade snapshot after the
   cluster ran on its target minor; rescue entries kept for the bundled minor
   and the next higher one.
5. **Strict confinement:** `snap-refresh-observe` over the snapd socket,
   executing the stash under `$SNAP_COMMON`, and the helper running under
   k8sd's profile are untested; the strict branch is stale (no etcd).
6. **Base match.** The stash and the wrapper of the older revision are
   assumed to share a base (core22 today). It must be re-checked on every base
   change, and whether 1.38 keeps core22 is not known.
7. **1.37 window.** Whether any 1.37 revision built with etcd v3.7.1
   (2026-09-03 to 2026-09-28) reached users needs the store's revision
   history.
8. **Shipped etcd 3.7.x.** Claims about etcd behaviour (cancel handler,
   forced snapshot, schema and WAL gates) were checked against v3.7.1 and
   v3.6.17 only.
9. **Per-node or coordinated pre-upgrade snapshot** (an etcd marker key is the
   alternative listed in CLI Changes).
10. **Cluster-wide effect of a cancel.** A cancel on one node also ends a
    rolling downgrade that other nodes are in the middle of (documented as a
    conscious choice). Whether the upward-step path should also refuse while
    a member runs the target binary (only the marker path does) is open.

# Implementation Details

## API Changes
<!--
This section MUST mention any changes to the k8sd API, or any additional API
endpoints (and messages) that are required for this proposal.

Unless there is a particularly strong reason, it is preferable to add new v2/v3
APIs endpoints instead of breaking the existing APIs, such that API clients are
not affected.
-->
none — no k8sd REST API or k8s-snap-api changes. The downgrade is driven via
the etcd client already available in k8sd
([pkg/client/etcd/client.go](https://github.com/canonical/k8sd/blob/61a67e5771954b6305c2dd816fd01d8a7f0780ed/pkg/client/etcd/client.go)
embeds `clientv3.Client`, whose maintenance client exposes
`Downgrade(ctx, action, version)`).

## CLI Changes
<!--
This section MUST mention any changes to the k8s CLI, e.g. new arguments,
different outputs.
-->
Five new **hidden** commands (not part of the public CLI contract; follow the
existing `x-snapd-config`, `x-cleanup` pattern), plus a k8sd start-up task and
one operator override. Terms used below:

| Term | Meaning |
|------|---------|
| `B_cur`, `B_tgt` | etcd major.minor bundled in the revision that runs the hook (the old one) and in the refresh target |
| cv | the persisted cluster version, read from the local member's `GET /version` (`etcdcluster`) |
| sv | the **storage version** of the local backend, read through `Status`. Not the server version: in the etcd code snippet under "Why the downgrade breaks", `sv` is the binary's server version |
| `DowngradeInfo` | etcd's downgrade state (`Enabled`, target), read through `Status` |

1. `k8s x-etcd prepare-downgrade` — invoked by the snap `pre-refresh` hook.
   Inputs: current binary version from the **old** revision's own
   `$SNAP/bom.json`; target revision discovered from snapd's in-progress
   refresh change, with the target's etcd version read from the mounted
   `/snap/k8s/<rev>/` tree (see Implementation notes); persisted cluster
   version (`cv`) read from the **local member's** `GET /version` endpoint;
   downgrade info and the **local** storage version from the maintenance
   `Status` RPC. The decision is made from this state, never by mapping the
   error of a validate/enable call: once the first node enables the downgrade,
   the leader's monitor moves `cv` to the target within about one monitor
   interval, and from then on validate/enable return
   `ErrInvalidDowngradeTargetVersion` (etcd checks `target == cv − 1` before it
   checks `Enabled`). When the target cannot be determined unambiguously the
   command warns, writes an audit line ("ambiguous → skipped") and exits 0
   with **no mutation and no cancel**: a false negative strands at most one
   member, which the guard and layer 2 recover without data loss, whereas a
   false positive changes cluster-wide state on a healthy cluster (`cv ==
   B_cur` holds on every healthy newest-minor cluster, so it cannot tell an
   upgrade from a downgrade). Decision matrix (major.minor granularity):

   | # | Condition | Meaning | Action |
   |---|-----------|---------|--------|
   | 1 | worker node / no etcd args | not an etcd member | exit 0 |
   | 2 | target cannot be determined unambiguously | skipped | warn, audit "ambiguous → skipped", exit 0; **no mutation, no cancel, no snapshot** |
   | 3 | `B_tgt ≥ B_cur` | forward refresh | `B_tgt == B_cur` (patch refresh): nothing to do. `B_tgt > B_cur` (upward crossing): if a downgrade to a lower target is enabled → cancel path 1 ([Cancelling an enabled downgrade](#cancelling-an-enabled-downgrade)); a cancel deadline is a failure: warn, exit 0. **etcd unreachable → warn, exit 0** (never block upgrades). The pre-upgrade snapshot (item 3) runs as well. This row is why 1.37 must carry the command: on a 1.37 → 1.38 refresh the hook that runs is 1.37's. |
   | 4 | `B_tgt < B_cur` ∧ `cv == B_tgt` ∧ downgrade **not** enabled ∧ local storage version == `B_tgt` | **canary rollback** (cluster never moved) | no-op, exit 0 |
   | 5 | `B_tgt < B_cur` ∧ (downgrade enabled with target `B_tgt` ∨ `cv == B_tgt`), row 4 not matched | already armed by this or another node (resume after abort, concurrent hooks) | skip validate/enable; write the pending-arm marker; wait for the **local** cv and storage version to reach `B_tgt` (step f), then step g |
   | 6 | `B_tgt < B_cur` ∧ `cv == B_cur` ∧ no downgrade enabled ∧ `B_tgt == cv − 1` | real, supported downgrade | full preparation (below); exit 0 |
   | 7 | `B_tgt < B_cur` ∧ `B_tgt < cv − 1` | multi-minor skip | exit 1: "unsupported: spans more than one etcd minor" |
   | 8 | `B_tgt < B_cur` ∧ etcd unreachable | confirmed downgrade, cannot prepare | exit 1 (abort refresh — staying on current revision is the safe state), unless the operator override applies |

   Full preparation (row 6), bounded by an internal 8-minute budget (snapd
   hard-kills hooks at 10 minutes):
   a. health check: quorum and the leader reachable, no active alarms (a
      single dead member does not block; unreachable members are logged)
   b. free-space check ≥ ~1.2× local DB size
   c. DR snapshot to `$SNAP_COMMON/var/lib/etcd-backup/` (atomic: `.part`
      file + rename; rotate keep-3)
   d. `Downgrade(VALIDATE, B_tgt)` — only reached when `cv == B_cur` and no
      downgrade is enabled; on `ErrInvalidDowngradeTargetVersion` re-read the
      state once: if another node enabled in the meantime (row 5 now
      applies) resume at step f, otherwise exit 1
   e. `Downgrade(ENABLE, B_tgt)` — same re-read on any error
      (`ErrInvalidDowngradeTargetVersion`, or `ErrDowngradeInProcess` in the
      seconds before `cv` moves → row 5); then write the pending-arm marker
      `downgrade-armed.json`
   f. poll the **local** member until its cv (local `/version`,
      `etcdcluster`) == `B_tgt` **and** its storage version == `B_tgt`. The
      storage version alone can already equal `B_tgt` while the ENABLE has not
      applied locally yet, so both are required. Each node stops only its own
      member, so the local state gates the swap; other members' versions are
      logged
   g. if the local member is raft leader and another voter exists →
      `MoveLeader` (skipped on single-node)

   The upgrade direction (row 3) has its own budget, also inside the 10-minute
   limit: at most 1 minute to confirm a cancel plus the snapshot budget,
   which is sized from the local DB size at an assumed minimum throughput (to
   be measured) and capped so that both stay well below the limit. The two
   directions are mutually exclusive, so the budgets do not add up.

   On any failure → exit non-zero → snapd **aborts the refresh** before any
   service stop (the safe state), unless the operator override applies. If
   the failure is after step e, this hook issued the ENABLE and no member
   runs the lower binary yet, the hook cancels the downgrade (cancel path 2)
   before exiting. Otherwise the enabled downgrade is left in place (it is
   valid for both binaries). It clears when the refresh is retried (row 5
   resumes) or through the other cancel paths, including the pending-arm
   marker, which also covers a later task of the same refresh failing and
   snapd undoing it (see
   [Cancelling an enabled downgrade](#cancelling-an-enabled-downgrade)).
   Audit: append one JSON line per run (versions, cv, matrix row, result) to
   the backup dir — the integration test asserts on it so the mechanism can
   never silently no-op.

   **Operator override.** The hooks read a documented setting with
   `snapctl get`: `etcd.downgrade-preparation=skip:<target-rev>` (the name is
   proposed). The value is **bound to a target revision**. Every consumer
   (`prepare-downgrade`, `preupgrade-snapshot` and `stash-rescue-binary`)
   compares it with its own target revision (the discovered one in the old
   revision's `pre-refresh`, its own `$SNAP_REVISION` in `post-refresh`) and
   ignores a value for another revision. A one-shot value would not work:
   snapd keeps configuration per revision and restores it on revert, and the
   `snapctl unset` of a failed hook is discarded with the hook, so an unset
   value can come back. Instead k8sd clears the value on the first start of a
   revision other than the bound one. When it matches, rows 7 and 8 and any
   validation or preparation failure become warnings that point to the
   restore layer (layer 3) and the command exits 0. Without it row 8 would
   block the main rollback motivation: if etcd 3.7 itself is crashing, the
   refresh away from it is refused and `snap revert` then depends on layer 2,
   which needs a running 3.7 binary.

2. `k8s x-etcd prestart-check` — invoked by the etcd service wrapper before
   `exec` (the new revision runs it on every start, including after `snap
   revert`). etcd is not running at that point, so the guard reads the **local
   bbolt backend offline** and makes no peer or network queries (a single
   node has no peers, a stranded HA member passes a peer check because its
   peers report the lower cluster version, `--initial-cluster` goes stale,
   and probes add latency to a whole-cluster power-up):
   - read own binary version from `$SNAP/bom.json`; open `member/snap/db`
     read-only with a short timeout; read the `meta` bucket's `storageVersion`
     and the `cluster` bucket's `clusterVersion`;
   - `binary < storageVersion` ∨ `binary < clusterVersion` → print exact cause
     and recovery (k8sd attempts the automatic recovery on start; if that
     fails, re-refresh to the newer track and downgrade via a hooked
     revision, or restore the pre-upgrade snapshot) → exit 1. etcd 3.6 fails
     on the storage version first (`schema.Validate`), the panic follows on
     the cluster version, so both values are checked;
   - **open timeout → fail closed**, exit 1: guard and recovery both take the
     shared lock, which is compatible, so a timeout means another process
     holds the exclusive lock, i.e. a running etcd (normally the recovery
     helper), and a second etcd must never be exec'd;
   - no data dir (fresh node) or a parse error → warn and **fail open**:
     `exec` etcd, as for `binary ≥` both versions. The guard must never block
     a legitimate start;
   - the recovery helper bypasses the guard through the wrapper's binary
     override (`K8S_ETCD_BINARY`, see the k8sd start-up task).

3. `k8s x-etcd preupgrade-snapshot` — invoked by the snap `pre-refresh` hook
   (layer 3). Shares target-revision discovery with `prepare-downgrade`.
   - acts only when `B_tgt > B_cur` (the refresh crosses an etcd minor
     boundary upwards); patch refreshes, downgrades and ambiguous targets are
     no-ops;
   - **per node**: the hook cannot use the k8sd API and any skip logic would
     be based on node-local `$SNAP_COMMON`, so every control plane node takes
     its own snapshot. No cluster-wide restore point is claimed. There is no
     skip: each run retakes the snapshot and replaces an earlier one for the
     same from→to pair, so a retry after an aborted upgrade does not keep a
     stale snapshot that would discard newer writes. *(Alternative, not
     chosen: coordinate through an etcd marker key, e.g.
     `/k8s/preupgrade-snapshot/<from>-to-<to>`, so that only the first node
     writes. It adds an etcd write to every node's upgrade path and ties
     snapshotting to a healthy cluster.)*
   - health check: quorum and the leader reachable (a single dead member does
     not block), free space ≥ ~1.2× local DB size, then a snapshot taken from
     the **leader** through the etcd client, written to a `.part` file and
     renamed, mode 0600; the time budget is sized from the DB size (see the
     upgrade-direction budget under item 1) and stays below the hook limit;
   - writes a JSON sidecar (snap revision, etcd version, cluster version,
     members, snapshot hash);
   - **restore tool**: the snap ships neither `etcdctl` nor `etcdutl`
     (`override-prime` copies only `bin/etcd`). `etcdutl` must be primed next
     to `etcd` and needs the same LIEF interpreter and `RPATH` patch
     (`patch-elf-with-lief.sh`) as `etcd`, or the restore must go through a
     shipped code path; the restore tool is part of this work;
   - etcd unreachable on this node → warn, exit 0 (never block upgrades);
     snapshot failure or budget exhaustion with a healthy cluster (quorum and
     leader reachable) → exit 1, aborting the refresh before any service
     stop (a warning under the operator override).
     *(Open decision: block, the default here because the restore point is the purpose of the step, or warn and continue with a documented override.)*

4. `k8s x-etcd stash-rescue-binary` — invoked by the snap `post-refresh` hook
   of the **newer** revision (the hook runs before `start-snap-services`, so
   before that revision's etcd has started), and by k8sd on start (below).
   Local-only. Copies `$SNAP/bin/etcd` and a JSON file (etcd version, snap
   revision, base such as `core22`, interpreter path, `OPENSSL_MODULES`) into
   a per-revision directory `$SNAP_COMMON/var/lib/etcd-rescue/<major.minor>/<rev>/`
   (mode 0700): the directory is written as `<rev>.part` and renamed, then
   the symlink `<major.minor>/current` is replaced atomically (`rename` of a
   new symlink over the old one) and the previous `<rev>` directory is
   removed afterwards. Replacing an existing stash of the same minor is
   therefore not a rename onto a non-empty directory, and re-stashing the same
   revision finds a complete directory and succeeds without change. Skips
   worker nodes and non-etcd datastores. A failure of the hook fails it, so
   the refresh is undone before the new etcd starts; a refresh without a
   rescue binary would strand later rollbacks. *(Open decision: fail, as
   here, or warn; the operator override turns it into a warning.)*

5. `k8s x-etcd cancel-downgrade` — a local manual escape hatch for an enabled
   downgrade that no automatic path has cleared (for example a member that
   stays unreachable while the k8sd task retries). It uses the etcd client
   and the safety checks of cancel path 3 (every member reachable, none with
   a storage version above the target), confirms by polling the local
   `DowngradeInfo.Enabled`, and otherwise prints the unmet check and exits 1.
   It is named in the troubleshooting page. All cancel paths are specified in
   [Cancelling an enabled downgrade](#cancelling-an-enabled-downgrade).

6. **k8sd start-up task** (no CLI), started from `onStart`:
   - a synchronous, bounded recovery precheck that gates `k8s.etcd` in
     `ensureRunningServices`, and the asynchronous recovery with its
     periodic re-check, as described in
     [Why k8sd also recovers on start](#why-k8sd-also-recovers-on-start). The
     recovery starts the helper by executing the **current revision's etcd
     wrapper** with `K8S_ETCD_BINARY` pointing at the stash binary (the
     wrapper skips the guard and `k8s::common::execute` execs the override,
     for etcd only), instead of reimplementing the wrapper's bash argument
     and environment handling in Go;
   - the stash step (command 4) whenever the bundled etcd minor is higher
     than every stashed minor, and its retention (see Configuration Changes);
   - the **cancel task** (cancel paths 3 and 4): it writes `last-bundled-minor`
     on every start and runs after this node's own upward step or when a
     pending-arm marker names this revision, with the preconditions and
     retry behaviour specified in
     [Cancelling an enabled downgrade](#cancelling-an-enabled-downgrade);
   - clearing of the pending-arm marker on the first start of a different
     revision, and of an operator override bound to another revision.

## Database Changes
<!--
This section MUST mention any changes required in the k8sd database schema or
internal types.
-->
none.

## Configuration Changes
<!--
This section MUST mention any new configuration options or service arguments
that are introduced.
-->
One new configuration option: the operator override
`etcd.downgrade-preparation=skip:<target-rev>`, read by the hooks with
`snapctl get` (name proposed, see Open questions; the value is bound to a
revision, see CLI Changes). No new service arguments. Three kinds of
snapshot exist; do not confuse them:

| Kind | Taken by / when | Stored | Lifetime | Purpose |
|------|-----------------|--------|----------|---------|
| DR snapshot | `prepare-downgrade`, row 6 step c, before ENABLE | `$SNAP_COMMON/var/lib/etcd-backup/snapshot-<ts>.db` | keep the latest 3 | safety net for the downgrade; not part of the downgrade itself |
| Pre-upgrade snapshot (layer 3) | `preupgrade-snapshot`, old revision's `pre-refresh` hook, on an upward etcd minor crossing, per node | `$SNAP_COMMON/var/lib/etcd-backup/preupgrade-<from>-to-<to>-<ts>.db` + `.json` sidecar | retaken on every run; exempt from the keep-3 rotation; pruned by k8sd retention | restore point of last resort; loses writes made since |
| snapd snapshot | `snap save`, and snapd's automatic snapshot on `snap remove` | snapd's snapshot store | snapd's | includes **all** of `$SNAP_COMMON` (see below) |

New on-disk artifacts:

| Path | Content |
|------|---------|
| `$SNAP_COMMON/var/lib/etcd-backup/` | the two snapshot kinds above and the audit log (one JSON line per hook run) |
| `$SNAP_COMMON/var/lib/etcd-rescue/<major.minor>/<rev>/etcd` + `etcd.json` | rescue binary stash (etcd version, snap revision, base, interpreter path, `OPENSSL_MODULES`) written by the newer revision's `post-refresh` hook, or by k8sd on start for installs and joins; the symlink `<major.minor>/current` points at the active `<rev>` and is replaced atomically, then the old `<rev>` directory is removed |
| `$SNAP_COMMON/var/lib/etcd-downgrade/last-bundled-minor` | the bundled etcd minor that k8sd last concluded its start-up cancel task for; written by 1.37's and 1.38's k8sd on every start (see Cancelling an enabled downgrade); absent = upward step |
| `$SNAP_COMMON/var/lib/etcd-downgrade/downgrade-armed.json` | pending-arm marker `{target, source-rev}`, written by the hook after ENABLE and on resume; cleared by the first k8sd start of a different revision and by a confirmed cancel |

Snapshots contain every Secret in the cluster: root-only (0600). k8s-snap has
no `snapshots.yaml`, so **all** of `$SNAP_COMMON` (etcd data, up to 3 DR
snapshots, the pre-upgrade snapshot and the rescue binaries) goes into
`snap save` and into snapd's automatic snapshot on `snap remove`, on classic as
well as on strict (size). Pruning needs an owner: **k8sd start** is the
retention owner. It removes a pre-upgrade snapshot once the cluster has run
on its target minor for a retention period (proposed 30 days, open) and keeps
rescue entries only for the bundled etcd minor and the next higher one. It
prunes in the same serialized task as recovery, so a prune never races a
running helper.

The existing `$SNAP_COMMON/args/etcd` is not guaranteed to be valid for both
binaries. etcd 3.7.1 removed the 3.6 `--experimental-*` flags and the
`--discovery*` flags. The args k8sd writes by default are compatible, but
operator-supplied extra arguments may not be, so a downgrade helper that
fails to parse its flags must fail fast with a clear message (see layer 2).

## Documentation Changes
<!--
This section MUST mention any new documentation that is required for the new
feature. Most features are expected to come with at least a How-To and an
Explanation page.

In this section, it is useful to think about any existing pages that need to
be updated (e.g. command outputs).
-->

- Update the upgrade/downgrade documentation: recommended downgrade path is
  `snap refresh --channel=<lower track>`. `howto/upgrades.md` currently
  advertises `snap revert k8s` for failed upgrades; across an etcd minor
  boundary it must say that revert relies on k8sd's start-up recovery (layer 2,
  using the stashed rescue binary) and that the pre-upgrade snapshot is the
  fallback. Document the operator override and when to use it (etcd 3.7
  itself is failing).
- Troubleshooting page covering the strand scenarios: (a) intentional
  `snap revert`, (b) **aborted-upgrade auto-revert** — what k8sd does on
  start, how to read its log, and how to restore from the pre-upgrade
  snapshot when it cannot recover, and (c) a **cluster left pinned at the
  older version** (cv stays at 3.6 on a 3.7 cluster with an enabled
  downgrade, for example after an undone downgrade refresh): how to read
  the state and how to clear it with `k8s x-etcd cancel-downgrade`.
- 1.37 release notes: 1.38 moves etcd to 3.7; upgrade from a 1.37 revision at
  or above the minimum revision; a per-node pre-upgrade snapshot is taken
  automatically. 1.38 release notes: downgrading across the etcd 3.6/3.7
  boundary needs the **currently installed (source) revision** to contain the
  hook, and the target (1.37) to contain the recovery (minimum revision
  numbers listed at release time). For `snap revert` the target is the exact
  revision the node upgraded from, so the minimum revision also applies to the
  upgrade source.

## Testing
<!--
This section MUST explain how the new feature will be tested.
-->

- **Release gate**: the boundary tests below need a snap that bundles etcd 3.7.
  The published 1.38.0-rc.1 still bundles etcd 3.6.17, so they cannot run
  until a 3.7 snap exists (see Release targeting and ownership). Tests read
  etcd state through etcd's `/version` endpoint or the Go client; the snap
  ships no `etcdctl`.
- **Integration (existing suite)**: `test_version_downgrades_with_rollback`
  ([tests/integration/tests/test_version_upgrades.py](https://github.com/canonical/k8s-snap/blob/4c8a5437d887316d82309829eee723d40a18ab22/tests/integration/tests/test_version_upgrades.py))
  must pass across the 1.37 ↔ 1.38 boundary, including the rollback segments;
  assert after each segment that `k8s.etcd` is active and data written *after*
  the upgrade (i.e. while on 1.38) is still present after the downgrade —
  this is the no-data-loss assertion.
- **Anti-silent-no-op**: after a hooked downgrade of an HA cluster, assert
  the audit logs contain exactly **one** row-6 (full preparation) entry
  cluster-wide for the expected target and row-5 entries on the other nodes;
  upward crossings log row 3. `snap revert` and the undo run no hook, so
  there assert k8sd's recovery log lines instead (binary source chosen,
  validate/enable or skip, helper stopped, bundled etcd started). A refresh
  that "worked" without the mechanism firing is a test failure.
- **Integration (new cases)**:
  - canary rollback: upgrade 1 of 3 CP nodes to 1.38, roll it straight back
    → succeeds, no downgrade is enabled, k8sd start-up recovery is a no-op;
  - abort-and-resume: abort a downgrade after the hook arms it, refresh back
    to 1.38 (assert that the 1.37 hook cancels on the upward crossing, that
    local `DowngradeInfo.Enabled` becomes false and that the cluster version
    returns to 3.7); downgrade again (assert the resume path);
  - revert down, then revert back up: `snap revert` a node 1.38 → 1.37
    (layer 2 enables the downgrade; 1.37's k8sd persists its minor), then
    `snap revert` it back to 1.38 (no hooks run) → assert that the k8sd
    start-up task cancels and cv returns to 3.7. This fails if 1.37 does not
    write `last-bundled-minor`;
  - undone downgrade: on a 1.38 → 1.37 refresh the hook completes row 6 and
    a later task of the same change fails (a test-built 1.37 whose
    `post-refresh` fails) → snapd undoes and restarts 1.38 → assert that
    path 4 (pending-arm marker) clears the downgrade and cv returns to 3.7.
    Repeat with the hook itself failing after ENABLE (the marker is left, the
    next k8sd start of the source revision cancels);
  - `k8s x-etcd cancel-downgrade` on a cluster with an enabled downgrade →
    `Enabled` becomes false; refuses with the unmet check while a member is
    unreachable;
  - persisted minor: stop one member, then start k8sd after a revert back up →
    the cancel is not attempted, `last-bundled-minor` keeps its old value and
    the task retries; once the member is back the cancel is confirmed and the
    file is updated;
  - cancel does not undo recovery: a test hook pauses the recovery on the
    first reverted node of an HA cluster after ENABLE (the helper's storage
    version is above the target); another node then reverts back to 1.38 and
    makes its upward step → its cancel task refuses (storage version above
    the target); resume the recovery → its storage-version wait completes;
  - 1.38 patch refresh with 1.37 still retained (`refresh.retain=2`), also
    under a non-English `LANG` with its language pack → no `ENABLE`, no
    cancel, no snapshot; the audit line is either the patch-refresh no-op or
    "ambiguous → skipped";
  - **`snap revert` 1.38 → 1.37** on a single node and on HA: assert k8sd
    recovery completes from the rescue stash, etcd 3.6 starts, data written
    on 1.38 is present; repeat with the stash removed and the 1.38 revision
    still installed (second source);
  - **aborted upgrade (auto-revert)**: on a single node, start a 1.37 → 1.38
    refresh with a test-built 1.38 whose `configure` hook waits until the
    local storage version is 3.7 and then fails (otherwise the undo can win
    the race against etcd 3.7 and the test silently takes the "nothing to
    recover" branch) → snapd undo-reverts and **deletes the 1.38 revision** →
    assert recovery via the rescue stash after the 1.38 revision is gone,
    etcd 3.6 starts and the data is intact. (A failing service at
    `start-snap-services` is not used: a `Type=simple` unit's start succeeds
    once the process is forked, so injecting a failure there is unreliable.)
    A further run fails the refresh before the 1.38 `post-refresh` hook ran →
    etcd 3.7 never started, nothing to recover, etcd 3.6 keeps running;
  - stranded single node while the guard flaps: after the undo the wrapper
    guard exits 1 and the unit restarts repeatedly until it hits its start
    limit (`StartLimitBurst=5` within 10 s) → `ensureRunningServices` does
    not start `k8s.etcd`, recovery runs exactly once at a time, its final
    start `reset-failed`s the unit, and the unit reaches `active` afterwards,
    also after repeated `snap restart k8s.k8sd`;
  - stranded HA member: stop etcd on a member **before** node 1's ENABLE
    commits, then bring that member to 1.37 with `snap revert` or with the
    operator override (a plain refresh is refused by row 8 while its etcd is
    down) → the wrapper guard refuses the start with the recovery message,
    k8sd recovery completes via the stash without calling validate/enable
    (the cluster is already on 3.6);
  - fresh install / join on 1.38 (no `post-refresh` ever ran there): force
    the strand with the operator override set and etcd stopped on that node
    during the refresh to 1.37 (a hooked refresh would prepare the downgrade,
    recovery would be a no-op and the k8sd-written stash never used), remove
    the 1.38 revision with `snap remove k8s --revision=<rev>` → recovery
    works from the k8sd-written stash;
  - in-track window: build W (etcd 3.7.1) → N (3.6.17) inside one track →
    layer 2 recovers through the retained W; after W is pruned and with no
    stash it fails with the snapshot message;
  - recovery with no compatible binary (empty stash, no installed revision,
    or the recorded base missing) → fails with the snapshot message, k8sd
    does not start the bundled etcd, etcd does not start on a bad data dir;
  - recovery on an unhealthy cluster → the deadline hits, the helper is
    stopped, k8sd reports a status that says to retry, k8sd keeps serving;
    once quorum is back a retry succeeds;
  - an operator extra argument that etcd 3.7 rejects → the helper fails fast
    with a clear message;
  - wrapper guard with another process holding the data dir lock → exit 1,
    no second etcd;
  - k8sd start: on a node that is not bootstrapped, and while `k8s.etcd` is
    running (repeated `snap restart k8s.k8sd`) → k8sd becomes ready without
    waiting on recovery;
  - HA concurrent pre-refresh hooks converge: later nodes find the downgrade
    enabled / `cv == B_tgt`, skip validate/enable, wait for their local
    cluster and storage version, all members start on 3.6, `DOWNGRADE
    ENABLED` resets to false;
  - failed preparation after ENABLE (e.g. timeout at step f) with no member
    on the lower binary → the hook cancels before aborting the refresh;
  - single-node full downgrade 1.38 → 1.37;
  - etcd-down upgrade: stop `k8s.etcd` on one node, refresh 1.37 → 1.38 →
    refresh succeeds (warn-and-continue must not block upgrades);
  - etcd-down downgrade (3.7 crashing): refresh is refused without the
    operator override; with `skip:<target-rev>` it proceeds with a warning
    pointing to the restore layer; a value bound to another revision is
    ignored; k8sd clears the value on the first start of a different
    revision;
  - simulated unhealthy etcd on a downgrade path → refresh aborts, cluster
    keeps running on the current revision;
  - **pre-upgrade snapshot**: present on **every** CP node after 1.37 → 1.38
    (per node), absent after a patch refresh inside 1.37, retaken (not stale)
    on a retry after an aborted upgrade, one dead member does not block it,
    restores with the shipped `etcdutl`, sidecar correct;
  - **rescue stash**: after a 1.37 → 1.38 refresh the stash holds the 3.7
    binary and a JSON file with the right etcd version, revision, base and
    `OPENSSL_MODULES`; a second 1.38 revision of the same minor (patch
    refresh) replaces it through the symlink swap without failing the hook;
    it survives `refresh.retain` pruning and revert-then-refresh;
  - **strict**: recovery can execute the rescue binary / the previous
    revision's etcd under the strict profile, and the hook can reach snapd's
    REST API through `snap-refresh-observe` (blocks enabling revert support
    on the strict variant; the strict branch is stale, so this is untested
    today).
- **k8sd unit tests**:
  - target-revision discovery against a fake snapd REST API: tasks selected
    by `kind == link-snap` and `affected-snaps == ["k8s"]` (multi-snap and
    auto-refresh changes), the revision extracted with `\((x?[0-9]+)\)` from
    a **translated** summary, an empty answer treated as unusable, socket
    unreachable, candidates scan with one / several / differing-minor
    candidates; every ambiguous case → "ambiguous → skipped", exit 0, no
    mutation, no cancel;
  - the decision matrix rows 1–8 against a fake etcd client, including both
    state-based cases: (a) after the first node enabled the downgrade
    (`cv == B_tgt`, or downgrade enabled with target `B_tgt`) → no
    validate/enable call, wait for the local cluster and storage version; (b)
    `cv == B_cur` where validate/enable return
    `ErrInvalidDowngradeTargetVersion` because another node enabled in
    between → re-read, resume. Also the row 4 / row 5 split (`cv == B_tgt`
    but local storage version still `B_cur` → wait, not no-op), a wait that
    does not pass while the local cv is still `B_cur` even though the local
    storage version already equals `B_tgt`, a same-minor patch refresh in
    row 3 (no cancel even with a downgrade enabled), etcd-down upgrade vs
    downgrade asymmetry, the operator override bound to a revision (matching,
    other revision, each of the three consumers) and the single-node
    move-leader skip; the pending-arm marker is written after ENABLE and on
    resume;
  - cancel: a fake client whose `CANCEL` returns success without clearing
    `Enabled` → the poll hits its deadline and the hook warns and exits 0 (the
    k8sd task retries); a cancel that takes effect → success;
  - wrapper guard offline reader: storage version 3.7 / `cv` 3.6 with a 3.6
    binary blocks; single node; no data dir and parse error → fail open;
    lock held by another process (`ErrTimeout`) → fail closed;
  - recovery: `NeedsRecovery` reads both storage version and `cv`;
    `FindCompatibleBinary` (same major.minor as `max(storage version, cv)`
    only, `x<N>` revisions, stash first); bbolt open timeout when etcd holds
    the lock → skip; not initialized → skip without error; the precheck
    gates the etcd start in `ensureRunningServices`; overall deadline; the
    helper is started through the wrapper with `K8S_ETCD_BINARY` and the
    stash's `OPENSSL_MODULES` is not overridden by the wrapper environment;
    the final start `reset-failed`s the unit; the periodic re-check;
  - `stash-rescue-binary` (atomic write, JSON content, symlink swap, re-stash
    of the same revision and minor does not fail, k8sd-start stash and pruning
    serialized with recovery);
  - the k8sd cancel task: `last-bundled-minor` written on every start and
    absent = upward step; fires only on an upward step with a downgrade
    below the bundled minor enabled; refuses while any member is unreachable
    or reports a storage version above the target (path 4 also while a
    member runs the target binary); the new minor is persisted only after
    the task concludes; the marker is cleared on the first start of a
    different revision and acted on when it names the own revision.

## Considerations for backwards compatibility
<!--
In this section, you MUST mention any breaking changes that are introduced by
this feature. Some examples:

- In case of deleting a database table, how do older k8sd instances handle it?
- In case of a changed API endpoint, how do existing clients handle it?
- etc
-->

- **What ships where** is specified once, in the ship table and the "who runs
  what" table under
  [Release targeting and ownership](#release-targeting-and-ownership). The
  consequences for rollout, with 1.37 already published to
  beta/candidate/edge and 1.38 the first etcd 3.7 release:
  1. 1.37 gets every row marked for it **before 1.37 stable**. 1.37
     revisions published earlier (beta/candidate rev 6193, edge rev 6262)
     lack them, so the release notes state minimum revisions;
  2. 1.38 gets every row marked for it, and etcd 3.7 (a bump after
     1.38.0-rc.1). The cancel task and the persisted-minor file are a
     release gate: after a `snap revert` back to 1.38 no hook runs, so they
     are the only cancel path there;
  3. no backport to `release-1.36` is required: 1.36 → 1.37 crosses no etcd
     minor boundary at the current heads. The exception is a 1.37 revision W
     built in the 2026-09-03 to 2026-09-28 window with etcd v3.7.1: a refresh
     from W to a later 1.37 revision N (etcd 3.6.17) is covered by N's layer
     2 through the retained W (`refresh.retain` defaults to 2) until W is
     pruned (see Release gates; whether any was published is unverified).
     Direct 1.36 → 1.38 is unsupported (minor skipping);
  4. no backport to ≤1.32 (all ship 3.6.x) — the commands no-op there.

  Release notes must state minimum revisions: downgrades involving revisions
  that predate the change stay broken (documented; recovery via re-upgrade
  then hooked downgrade). Because `snap revert` returns to the exact revision
  the node upgraded from, the minimum revision constrains the **upgrade
  source** as well as the downgrade target. `snap revert` runs no
  pre/post-refresh hooks but does run the target revision's `configure` hook,
  so it relies on layer 2 and the stash.
- **Aborted-upgrade exposure exists from day one of 1.38** and is reduced by
  what 1.37 and 1.38 ship: k8sd recovery with the rescue stash covers aborts
  after 1.38's etcd started (the undo deletes the 1.38 revision, so the stash,
  not snapd retention, makes this work); an abort before 1.38's `post-refresh`
  hook ran never moved the cluster version; and the pre-upgrade snapshot
  covers the rest. Without these, single-node clusters strand on *every*
  aborted 1.37 → 1.38 upgrade (cv moves to 3.7 seconds after etcd 3.7
  starts); HA clusters only when the aborted node was the last to upgrade.
- No API/DB changes → no mixed-version k8sd concerns; old and new k8sd
  binaries interoperate as today.
- Enabling the etcd downgrade sets the cluster version to the older minor and
  the cluster starts speaking the older protocol immediately (3.7-only
  features become unavailable even before any binary is swapped) — this is
  upstream-defined behavior and will be documented.
- **Abort/rollback ordering** follows upstream: to abort an in-progress
  downgrade, members are refreshed *back* to the newer track, and the cancel
  is explicit. The paths, their preconditions and the state they keep are
  specified once in
  [Cancelling an enabled downgrade](#cancelling-an-enabled-downgrade). The
  members on the old binary never panic during the abort, because the monitor
  lifts the cluster version only once every member runs the newer binary.
- **Interruption at any step is covered by construction.** The mutations are
  few and each is idempotent or guarded by the observed state: the cancel,
  the `enable` raft write, `MoveLeader`, the stash and marker writes, and
  layer 2's stop of the etcd unit, helper start and bundled start. Read-only
  steps come before them and wait/cleanup steps after; post-enable states are
  valid for *both* binary versions. Retries converge via the resume row
  (downgrade), the cancel paths (upgrade) or a re-run of layer 2 on the next
  precheck. A failure after `enable` is handled by cancel path 2 (no member
  runs the lower binary yet) or by the pending-arm marker (the refresh is
  undone later). Timeout risk is bounded by the internal hook budgets (snapd
  hard hook limit: 10 minutes) and, for layer 2, by its overall deadline.
- FIPS builds: the change only adds etcd client calls over the existing
  TLS-configured client; no new crypto surface.

## Implementation notes and guidelines
<!--
In this section, you SHOULD go into detail about how the proposal can be
implemented. If needed, link to specific parts of the code (link against
particular commits, not branches, such that any links remain valid going
forward).

This is useful as it allows the proposal owner to not be the person that
implements it.
-->

### k8s-snap: `snap/hooks/pre-refresh` and `k8s/wrappers/services/etcd`

[snap/hooks/pre-refresh](https://github.com/canonical/k8s-snap/blob/4c8a5437d887316d82309829eee723d40a18ab22/snap/hooks/pre-refresh)
gains the pre-upgrade snapshot and downgrade preparation after the existing
`x-snapd-config disable`:

```bash
# Prepare etcd for a possible downgrade to an older etcd minor version, and
# take a snapshot before an upgrade to a newer one.
k8s::cmd::k8s x-etcd prepare-downgrade
k8s::cmd::k8s x-etcd preupgrade-snapshot
```

[k8s/wrappers/services/etcd](https://github.com/canonical/k8s-snap/blob/4c8a5437d887316d82309829eee723d40a18ab22/k8s/wrappers/services/etcd)
gains the guard between sourcing `lib.sh` and `k8s::common::execute etcd`:

```bash
# Fail fast with recovery instructions when the local etcd data dir is newer
# than the bundled etcd (offline read, no network).
k8s::cmd::k8s x-etcd prestart-check
```

Both hooks must propagate the exit code (`#!/bin/bash -e` already does).

The etcd wrapper (not `k8s::common::execute`, which every service shares)
implements the binary override `K8S_ETCD_BINARY`. When it is set, the wrapper
**skips `prestart-check`** and `k8s::common::execute` execs that binary instead
of `$SNAP/bin/etcd`; the override is honoured only for `service_name == etcd`.
k8sd's recovery uses it to start the rescue binary through the current
revision's wrapper, so argument assembly (the bash quote removal of
`args/etcd`), env files, `ulimit` and `GOTRACEBACK` are identical to the real
service by construction. k8sd exports the stash JSON's `OPENSSL_MODULES` (and
the other loader variables it records) into the wrapper's environment. The
wrapper's `setup_env` and the `env -S` expansion of `args/etcd-env` must not
override them: the exported values win.

[snap/hooks/post-refresh](https://github.com/canonical/k8s-snap/blob/4c8a5437d887316d82309829eee723d40a18ab22/snap/hooks/post-refresh)
of the newer revision gains the rescue stash. It runs before
`start-snap-services`, so before that revision's etcd has started:

```bash
# Keep a copy of this revision's etcd so a rollback can recover the data dir.
k8s::cmd::k8s x-etcd stash-rescue-binary
```

`snap/hooks/configure` is unchanged. It runs on every `snap set`, install,
refresh and revert and cannot tell whether a refresh is failing, so it takes
no part in downgrade preparation (see Alternative solutions).

### k8sd: new hidden commands `k8s x-etcd …`

- Command wiring follows the existing hidden commands
  ([cmd/k8s/k8s_x_snapd_config.go](https://github.com/canonical/k8sd/blob/61a67e5771954b6305c2dd816fd01d8a7f0780ed/cmd/k8s/k8s_x_snapd_config.go));
  the root command has no `PersistentPreRun` requiring the k8sd socket, and
  these commands deliberately use **local files + the etcd client only**
  (`snapctl`-style local reads are precedented by `x-snapd-config`).
- **Target-revision discovery.** The hook runs as the old revision inside
  the refresh change. `snapctl refresh --pending` is not usable: snapd
  refuses it outside the `gate-auto-refresh` hook. `snap changes` /
  `snap change` text must not be parsed either: the PoC greps for
  `Refresh snap "k8s"`, which never matches snapd's `Refresh "k8s" snap…` or
  `Auto-refresh snap "k8s"` summaries, so its layer 1 is a no-op. Instead:
  1. query snapd's REST API over `/run/snapd.socket` for the in-progress
     changes of k8s, `GET /v2/changes?select=in-progress&for=k8s` (JSON).
     Select the task by `kind == "link-snap"` ∧ `data["affected-snaps"] ==
     ["k8s"]` (snapd attaches `affected-snaps` in
     `ctlcmd.StateChangeToChangeInfo`; checked in snapd
     [bca4970a](https://github.com/canonical/snapd/blob/bca4970a/overlord/hookstate/ctlcmd/helpers.go)),
     which also handles multi-snap and auto-refresh changes. Extract the
     revision from the summary `Make snap "k8s" (<rev>) available to the
     system` with the regex `\((x?[0-9]+)\)`: snapd passes the summary
     through `i18n.G`, but the ` (<rev>)` suffix is a substituted argument, so
     it survives translation, whereas the verb text must never be matched.
     `mount-snap` has already mounted the target, so its `bom.json` is at
     `/snap/k8s/<rev>/bom.json`. A pre-refresh hook always runs inside an
     in-progress change, so an **empty answer is unusable** (the filter
     failed), not a same-revision refresh. Classic confinement has socket
     access; strict needs the `snap-refresh-observe` interface;
  2. REST unavailable or the answer unusable → candidates are the
     `/snap/k8s/` entries matching `^x?[0-9]+$`, minus `$SNAP_REVISION`; one
     candidate → target; several → read all candidates' `bom.json` and use
     the etcd major.minor if they share one;
  3. still ambiguous (e.g. a 1.38 patch refresh with 1.37 still retained:
     `refresh.retain` defaults to 2 on classic) → **warn, write an audit
     line "ambiguous → skipped" and exit 0 with no mutation, no cancel and
     no snapshot**. `cv == B_cur` cannot be used as a tiebreak (it is true on
     every healthy newest-minor cluster, so it would arm a downgrade on a
     patch refresh), and neither can mount-unit or file mtimes (not a snapd
     contract). A false negative strands at most one member, which the guard
     and layer 2 recover without data loss; a false positive changes
     cluster-wide state. The hook never fails the refresh on ambiguity.
- Version sources: current binary version from `$SNAP/bom.json` (the hook
  executes the **old** revision's binary; `$SNAP` is old-scoped), target from
  the discovered revision dir. bom parsing mirrors `NodeKubernetesVersion`
  ([pkg/snap/snap.go](https://github.com/canonical/k8sd/blob/61a67e5771954b6305c2dd816fd01d8a7f0780ed/pkg/snap/snap.go));
  add a helper `ComponentVersionFromBOM(path, component)` (strip `v` prefix).
- **cv must come from the LOCAL member** (`GET https://<localhost>:2379/version`,
  TLS via `EtcdPKIDir()` = `/etc/kubernetes/pki/etcd`): the startup panic
  gates on the local backend — a lagging member may disagree with the cluster
  during transitions, and local reads are what `Recover()` later consults.
- etcd connection: `snap.EtcdClient(endpoints)`
  ([pkg/snap/snap.go](https://github.com/canonical/k8sd/blob/61a67e5771954b6305c2dd816fd01d8a7f0780ed/pkg/snap/snap.go));
  endpoints **parsed from `$SNAP_COMMON/args/etcd`** (`--listen-client-urls`)
  — never hardcode 2379, operators can override ports. clientv3 v3.6.7
  exposes `Downgrade`, `Status` (carries `storageVersion` and
  `downgradeInfo`), `Snapshot`, `MemberList`, `MoveLeader`, `AlarmList`.
- Decisions come from state, not from error mapping: read cv (local
  `/version`), downgrade info and the local storage version first, and call
  validate/enable only when `cv == B_cur` and no downgrade is enabled. After
  a failed validate/enable (`ErrInvalidDowngradeTargetVersion`, or
  `ErrDowngradeInProcess` in the seconds before cv moves) re-read the state
  once and resume if a downgrade to `B_tgt` is now enabled; otherwise hard
  failure with a message. `Downgrade(CANCEL)` is verified by state, not by
  its result: etcd's cancel handler logs its error and returns success (v3.6.17
  and v3.7.1), so after CANCEL poll the local
  `Status().DowngradeInfo.Enabled` until false or a deadline. There is no
  `ErrNoInflightDowngrade` mapping.

### k8sd: start-up recovery

`onStart` runs the synchronous, bounded recovery precheck before
`ensureRunningServices`, which must not start `k8s.etcd` while recovery is
needed or running, and then schedules the recovery (a goroutine with a bounded
context), the periodic re-check, the stash step and the cancel task. The PoC
code it builds on is in
[pkg/k8sd/app/etcd_downgrade.go](https://github.com/canonical/k8sd/blob/c9444470e43f98c50b5d2e56df14a0d32b785562/pkg/k8sd/app/etcd_downgrade.go),
which uses `downgrade.NeedsRecovery`, `FindCompatibleBinary` and `Recover`
([pkg/etcd/downgrade/recover.go](https://github.com/canonical/k8sd/blob/c9444470e43f98c50b5d2e56df14a0d32b785562/pkg/etcd/downgrade/recover.go)).
Orchestration shared with the hook lives in `PrepareDowngrade` /
`WaitForStorageVersion` / `CancelDowngrade`
([pkg/etcd/downgrade/downgrade.go](https://github.com/canonical/k8sd/blob/c9444470e43f98c50b5d2e56df14a0d32b785562/pkg/etcd/downgrade/downgrade.go)).
Behavior is as specified in
[Why k8sd also recovers on start](#why-k8sd-also-recovers-on-start).

### Cancelling an enabled downgrade

This is the only place that specifies the cancel; other sections link here.

An enabled downgrade (`DowngradeInfo.Enabled`) pins the cluster version at its
target even when every member runs the newer binary: the monitor does not lift
cv, and `CancelDowngradeIfNeeded` only fires when all members equal the target
(see Key etcd facts). After a downgrade was enabled, the newer revision
therefore needs an explicit cancel. etcd's cancel handler logs its errors and
returns success, so every cancel is **confirmed by state**: poll the local
`Status().DowngradeInfo.Enabled` until false, with a deadline. After the
cancel the monitor lifts cv once every member runs the newer binary (a single
node: immediately).

| # | Path | Runs in | Fires when | Preconditions | Not met / failure |
|---|------|---------|-----------|---------------|-------------------|
| 1 | Upward crossing | the old revision's `pre-refresh` hook (1.37's on a 1.37 → 1.38 refresh) | `B_tgt > B_cur` and a downgrade to a lower target is enabled (row 3) | etcd reachable | warn, exit 0; paths 3 to 5 remain |
| 2 | Failed preparation | the same hook that ran ENABLE | failure after ENABLE and no member runs the lower binary yet | none | exit non-zero (refresh aborted); the enabled downgrade is left in place and cleared by paths 1 or 3 to 5, or by a retry (row 5) |
| 3 | Start-up task, upward step | k8sd `onStart` of the revision that starts | bundled etcd minor > persisted minor (absent = upward) and a downgrade with a target below the bundled minor is enabled | every member reachable; none reports a storage version above the target | retry periodically (the recovery re-check cadence); the persisted minor is not updated |
| 4 | Start-up task, pending-arm marker | k8sd `onStart` of the **source** revision after an undone downgrade | the marker's `source-rev` is this revision, i.e. the downgrade never happened | as path 3, and no member runs the target binary (its `Status` version) | as path 3 |
| 5 | `k8s x-etcd cancel-downgrade` | operator, local | manual escape hatch | the safety checks of path 3 | prints the unmet check and exits 1 |

State kept in `$SNAP_COMMON/var/lib/etcd-downgrade/` (see Configuration
Changes):

- `last-bundled-minor`: k8sd writes the bundled etcd minor on **every** start
  (1.37's k8sd as well, which is why 1.37 must carry it). A missing file means
  an upward step; that is safe, because the task does nothing when no
  downgrade is enabled. The new minor is persisted only after the task
  **concludes**: no upward step, no downgrade to cancel, or the cancel is
  confirmed. While preconditions are unmet the file keeps its old value, so a
  k8sd restart does not lose the trigger.
- `downgrade-armed.json` (`{target, source-rev}`): the old revision's hook
  writes it after ENABLE and on a resume (row 5). The first k8sd start of a
  **different** revision clears it (the downgrade happened) and so does a
  confirmed cancel. A k8sd that finds a marker naming its own revision knows
  its refresh was undone after the hook had enabled the downgrade (a later
  task failed, and snapd restarted the old revision), and runs path 4. A
  failed hook leaves the marker too, so the next k8sd start of the source
  revision runs path 4 as well.

The cluster stays on the lower cv when the preconditions of paths 3 and 4 are
never met (for example a member stays down); the log names the unmet check and
`k8s x-etcd cancel-downgrade` is the operator's tool. Enabling a downgrade is
a cluster-wide write, so a cancel on one node also ends a rolling downgrade
that other nodes are in the middle of; a retry of their refresh arms it again
(row 6).

### PoC status

The PoC (k8sd `etcd-downgrade-safety` c9444470; k8s-snap
[1cc58fc](https://github.com/canonical/k8s-snap/commit/1cc58fc4241f690c0f07f2f8505c4fa94d83b00c)
hook and `lib.sh`, and
[edec57d](https://github.com/canonical/k8s-snap/commit/edec57debdd9744771fc84c7b888facf6536bcad)
with the test `test_etcd_downgrade_across_minor_version`) is **not yet the
implementation**:

- **Layer 1 is a no-op.** The hook passes `--target-revision <N>` taken from
  `k8s::util::refresh_target_revision`, which finds the change by grepping
  `snap changes` for `Refresh snap "k8s"`. snapd writes `Refresh "k8s"
  snap…` and, for auto-refresh, `Auto-refresh snap "k8s"`, so neither matches.
  The target is always empty and the hook warns and exits 0, i.e. it fails
  open, which also contradicts row 8. The REST-based discovery above replaces
  it.
- **The PoC test asserts nothing about the mechanism.** It goes from local
  main (etcd v3.6.17) to the previous track (v3.6.17), so it crosses no etcd
  boundary; it calls `/snap/k8s/current/bin/etcdctl`, which the snap does not
  ship (the snap contains `bin/etcd`, not `etcdctl`); and it only asserts
  that storage versions are non-empty. It must cross a real 3.6 ↔ 3.7
  boundary with two locally built snaps, read state through `/version` or the
  Go client, and assert on the audit line. It has not been run against
  `snap revert`, the undo path or strict confinement.
- **Layer 2 defects to fix before the PoC is the implementation:**
  1. the storage-version read opens bbolt read-only with no timeout and hangs
     on the file lock while etcd is running, which blocks `OnStart` on every
     restart → open with a short `Timeout`; `ErrTimeout` means another
     process holds the exclusive lock, i.e. etcd is running, so skip. Decide
     "etcd is running" from the lock, not from unit state;
  2. it calls `GetClusterConfig` before checking that the node is
     initialized, so k8sd exits on un-bootstrapped nodes → return early when
     there is no etcd data dir / the node is not initialized, and never turn a
     recovery precheck error into an `OnStart` failure;
  3. the helper etcd gets its arguments split with `strings.Fields`, which
     keeps the quotes of `--key="value"` → exec the current revision's
     wrapper with `K8S_ETCD_BINARY` instead of reimplementing the argument
     and environment assembly; watch the child process and abort when it
     exits;
  4. no overall deadline → one deadline over all of `Recover`; on timeout kill
     the helper (SIGTERM, `MoveLeader` first if it is the leader) and report
     a clear status;
  5. `snap stop` conflicts with the in-progress revert/undo change → retry
     with backoff or drive systemd directly; run recovery asynchronously, not
     on the synchronous `OnStart` path, behind the synchronous precheck that
     gates `ensureRunningServices`;
  6. `NeedsRecovery` reads only the storage version → read both storage
     version and cv;
  7. `FindCompatibleBinary` accepts any binary ≥ the storage version and
     skips `x<N>` local revisions → require the **same** major.minor as
     `max(storage version, cv)` and handle `x<N>` revisions;
  8. no double-start check → check the bbolt lock before starting the helper
     (the unit state flaps while the guard runs);
  9. recovery runs once per k8sd start and its deadline points straight at
     layer 3 → periodic re-check with bounded retries, and point at a retry
     first.
- **Orchestration defects.** The PoC's validate and enable still map only
  `ErrDowngradeInProcess` to success (they fail on
  `ErrInvalidDowngradeTargetVersion` once `cv` moved); `CancelDowngrade`'s
  `ErrNoInflightDowngrade` branch is dead because etcd never returns that
  error from cancel; the PoC hook has no cancel row and no pre-upgrade
  snapshot.
- **Unit-test gap.** The PoC has unit tests for version handling and the
  downgrade orchestration but none for `recover.go` (no `recover_test.go`).

### Key etcd facts (pinned at v3.7.1, commit `5e7fd0de`)

- Startup gate: `MustDetectDowngrade` panics when binary < cluster version,
  invoked on the member's **local** backend during `Recover()` — *before*
  raft catch-up (`server/etcdserver/api/membership/cluster.go`,
  `server/etcdserver/version/downgrade.go`). It does **not** consult
  `DowngradeInfo` directly — the enable works by moving cv down first; the
  proposal's storage-version wait is what makes the swap safe (sv only
  migrates after cv moves, see the `SetVersion` bullet below).
- Enable flow: `Downgrade(ENABLE)` → raft `DowngradeInfoSet` → cv set to
  target → `UpdateStorageVersionIfNeeded` migrates sv **on every running
  member independently** (no leader check in the monitor,
  `server/etcdserver/server.go`, `version/monitor.go`).
- A member that is **down when cv commits misses it locally**: the
  stranded-member trap. Recovery is to start a binary ≥ the stored cluster
  version so raft catch-up can bring the local cv down (the cluster may
  already be on the target, in which case validate/enable are skipped) —
  by hand "re-upgrade, then downgrade", or automatically via layer 2.
- 3.6↔3.7 schema is identical (`schemaChanges[V3_7] = {}`); no 3.7-annotated
  `InternalRaftRequest` fields, so the WAL gate passes.
- When all members reach the target, `CancelDowngradeIfNeeded` clears the
  downgrade flag automatically (~5 s cadence, leader-driven).
- `SetVersion` also runs `MustDetectDowngrade` during WAL replay
  (`server/etcdserver/api/membership/cluster.go`). That is safe only because
  applying a cv downgrade forces a snapshot (`server/etcdserver/apply/apply.go`
  in 3.6.17, `server/storage/backend.go` in 3.7.1), so replay does not start
  before the downgrade. The local wait for cv and storage version to reach the
  target, which completes after that apply, is what guarantees the forced
  snapshot exists before the swap: it is load-bearing, not incidental.
- `DowngradeValidate` checks `target == cv − 1` **before** it checks
  `DowngradeInfo.Enabled`, and `Downgrade(ENABLE)` validates first
  (`server/etcdserver/version/version.go`). Once the first node enables, the
  leader's monitor sets cv to the target within about one
  `monitorVersionInterval`; from then on validate and enable return
  `ErrInvalidDowngradeTargetVersion`, not `ErrDowngradeInProcess` (which is
  only seen in the seconds before cv moves). The flow therefore decides from
  state (cv, downgrade info, local storage version), not from RPC errors.
- etcd 3.6 fails earlier than the cv panic on a 3.7 storage version:
  `schema.Validate` ("version 3.7 is not supported"), because 3.6.17's
  `schemaChanges` has no `V3_7` entry (`server/etcdserver/bootstrap.go`,
  `server/storage/schema`). The gate is both cv and storage version.
- An enabled downgrade pins cv: while `DowngradeInfo.Enabled` has a target
  equal to cv, `decideClusterVersion` returns nil
  (`server/etcdserver/version/monitor.go`) even when every member runs the
  newer binary, and `CancelDowngradeIfNeeded` only fires when all members equal
  the target. Lifting cv again needs an explicit `downgrade cancel`; without a
  downgrade, cv lifts when every member reports the newer version (a single
  node: immediately).
- Concurrent enables from several nodes converge only through the state read:
  a later node's validate/enable fails with `ErrInvalidDowngradeTargetVersion`
  (or `ErrDowngradeInProcess` in the seconds before cv moves), so the hook
  treats "downgrade enabled with target `B_tgt`" and `cv == B_tgt` as already
  armed.
- `downgradeCancel` never returns an error: v3.6.17 `v3_server.go` and v3.7.1
  log the error from `DowngradeCancel` and return success, so
  `ErrNoInflightDowngrade`, a lost quorum and a timeout all look like success
  to the client. A cancel is only confirmed by reading the local
  `DowngradeInfo.Enabled` (`Status`, field 13). Re-check this on the 3.7.x
  that actually ships.

### Sequencing / rollout

1. Land every row of the [ship table](#release-targeting-and-ownership) on
   `main`, with the PoC defects fixed.
2. `release-1.37`, before 1.37 stable: every row marked for 1.37; record the
   minimum 1.37 revision.
3. 1.38: every row marked for 1.38, including the etcd 3.7 bump (after
   1.38.0-rc.1; a release gate). The cancel task and the persisted-minor
   file are a release gate together with it (see
   [Cancelling an enabled downgrade](#cancelling-an-enabled-downgrade)).
4. Build a snap with etcd 3.7, then enable/verify the downgrade CI across
   1.37 ↔ 1.38, including the anti-silent-no-op audit-log assertion and the
   revert/undo cases.
5. Release notes list minimum source and target revisions.
