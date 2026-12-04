# CI failure report

Data period: `2026-12` (through `2026-12-04T05:02:56Z`)

## Attribution and delta

- Observed failed jobs: 57/10364 = 0.5% (n=10364 jobs) (-2.5 pp)
- Failure pressure including blocked jobs: 0.5% (n=10364 jobs plus blocked) (-2.5 pp)
- Top attribution: `test.bug` owned by test owners (59.6% (n=57 facts) of inspected failures).

## Headline metrics

| Period | Runs | Failed jobs | Failure rate | Scheduled green | PR first-pass | Unclassified | M12 fact coverage |
|---|---:|---:|---|---|---|---|---|
| 2026-10 | 8 | 318 | 1.7% (n=18222 jobs) | 0.0% (n=8 runs) | n/a | 3.8% (n=318 facts) | 100.0% (n=318 expected failed jobs) |
| 2026-11 | 5 | 425 | 3.0% (n=14126 jobs) | 0.0% (n=5 runs) | n/a | 7.5% (n=425 facts) | 100.0% (n=425 expected failed jobs) |
| 2026-12 | 4 | 57 | 0.5% (n=10364 jobs) | 0.0% (n=4 runs) | n/a | 24.6% (n=57 facts) | 100.0% (n=57 expected failed jobs) |

## Failure attribution

| Class | Count | Share | Owner |
|---|---:|---|---|
| `test.bug` | 34 | 59.6% (n=57 facts) | test owners |
| `unknown` | 14 | 24.6% (n=57 facts) | unowned triage |
| `external.dependency` | 4 | 7.0% (n=57 facts) | external dependency |
| `product.bug` | 3 | 5.3% (n=57 facts) | product team |
| `infra.provisioning` | 2 | 3.5% (n=57 facts) | CI/infra |

## Integrity metrics

These are report metrics, not appendix material: they show whether apparent improvement came from running less.

- M9 unclassified share: 24.6% (n=57 failed job facts) (+17.1 pp)
- M11 jobs blocked by failed `Prepare Environment`: 0 across 0 prepare job(s).
- M12 failed-job fact coverage: 100.0% (n=57 expected failed jobs).
- M12 log availability among failed job facts: 96.5% (n=57 failed job facts).

### M10 tests collected per config

| Config | Min | Median | Max |
|---|---:|---:|---:|
| `ubuntu:22.04/amd64/1.32-classic/edge/unknown-flavor/lxd` | 42 | 42 | 42 |
| `ubuntu:22.04/amd64/1.33-classic/edge/unknown-flavor/lxd` | 48 | 48 | 48 |
| `ubuntu:22.04/amd64/1.34-classic/edge/unknown-flavor/lxd` | 53 | 53 | 53 |
| `ubuntu:22.04/amd64/1.35-classic/edge/unknown-flavor/lxd` | 65 | 65 | 65 |
| `ubuntu:22.04/amd64/1.36-classic/edge/unknown-flavor/lxd` | 70 | 70 | 70 |
| `ubuntu:22.04/amd64/1.37-classic/edge/unknown-flavor/lxd` | 70 | 70 | 70 |
| `ubuntu:22.04/amd64/latest/edge/unknown-flavor/lxd` | 73 | 73 | 73 |
| `ubuntu:22.04/arm64/1.32-classic/edge/unknown-flavor/lxd` | 42 | 42 | 42 |
| `ubuntu:22.04/arm64/1.33-classic/edge/unknown-flavor/lxd` | 48 | 48 | 48 |
| `ubuntu:22.04/arm64/1.34-classic/edge/unknown-flavor/lxd` | 53 | 53 | 53 |
| `ubuntu:22.04/arm64/1.35-classic/edge/unknown-flavor/lxd` | 65 | 65 | 65 |
| `ubuntu:22.04/arm64/1.36-classic/edge/unknown-flavor/lxd` | 70 | 70 | 70 |
| `ubuntu:22.04/arm64/1.37-classic/edge/unknown-flavor/lxd` | 70 | 70 | 70 |
| `ubuntu:22.04/arm64/latest/edge/unknown-flavor/lxd` | 73 | 73 | 73 |
| `ubuntu:24.04/amd64/1.32-classic/edge/unknown-flavor/lxd` | 42 | 42 | 42 |
| `ubuntu:24.04/amd64/1.33-classic/edge/unknown-flavor/lxd` | 48 | 48 | 48 |
| `ubuntu:24.04/amd64/1.34-classic/edge/unknown-flavor/lxd` | 53 | 53 | 53 |
| `ubuntu:24.04/amd64/1.35-classic/edge/unknown-flavor/lxd` | 65 | 65 | 65 |
| `ubuntu:24.04/amd64/1.36-classic/edge/unknown-flavor/lxd` | 70 | 70 | 70 |
| `ubuntu:24.04/amd64/1.37-classic/edge/unknown-flavor/lxd` | 70 | 70 | 70 |
| `ubuntu:24.04/amd64/latest/edge/unknown-flavor/lxd` | 73 | 73 | 73 |
| `ubuntu:24.04/arm64/1.32-classic/edge/unknown-flavor/lxd` | 42 | 42 | 42 |
| `ubuntu:24.04/arm64/1.33-classic/edge/unknown-flavor/lxd` | 48 | 48 | 48 |
| `ubuntu:24.04/arm64/1.34-classic/edge/unknown-flavor/lxd` | 53 | 53 | 53 |
| `ubuntu:24.04/arm64/1.35-classic/edge/unknown-flavor/lxd` | 65 | 65 | 65 |
| `ubuntu:24.04/arm64/1.36-classic/edge/unknown-flavor/lxd` | 70 | 70 | 70 |
| `ubuntu:24.04/arm64/1.37-classic/edge/unknown-flavor/lxd` | 70 | 70 | 70 |
| `ubuntu:24.04/arm64/latest/edge/unknown-flavor/lxd` | 73 | 73 | 73 |
| `ubuntu:26.04/amd64/1.32-classic/edge/unknown-flavor/lxd` | 42 | 42 | 42 |
| `ubuntu:26.04/amd64/1.33-classic/edge/unknown-flavor/lxd` | 48 | 48 | 48 |
| `ubuntu:26.04/amd64/1.34-classic/edge/unknown-flavor/lxd` | 53 | 53 | 53 |
| `ubuntu:26.04/amd64/1.35-classic/edge/unknown-flavor/lxd` | 65 | 65 | 65 |
| `ubuntu:26.04/amd64/1.36-classic/edge/unknown-flavor/lxd` | 70 | 70 | 70 |
| `ubuntu:26.04/amd64/1.37-classic/edge/unknown-flavor/lxd` | 70 | 70 | 70 |
| `ubuntu:26.04/amd64/latest/edge/unknown-flavor/lxd` | 73 | 73 | 73 |
| `ubuntu:26.04/arm64/1.32-classic/edge/unknown-flavor/lxd` | 42 | 42 | 42 |
| `ubuntu:26.04/arm64/1.33-classic/edge/unknown-flavor/lxd` | 48 | 48 | 48 |
| `ubuntu:26.04/arm64/1.34-classic/edge/unknown-flavor/lxd` | 53 | 53 | 53 |
| `ubuntu:26.04/arm64/1.35-classic/edge/unknown-flavor/lxd` | 65 | 65 | 65 |
| `ubuntu:26.04/arm64/1.36-classic/edge/unknown-flavor/lxd` | 70 | 70 | 70 |
| `ubuntu:26.04/arm64/1.37-classic/edge/unknown-flavor/lxd` | 70 | 70 | 70 |
| `ubuntu:26.04/arm64/latest/edge/unknown-flavor/lxd` | 73 | 73 | 73 |
| `unknown-os/unknown-arch/artifact/unknown-flavor/lxd` | 19 | 19 | 19 |

## Top signatures

| Signature | Occurrences | Runs | Class | Rule | Tests | Configs | Example |
|---|---:|---:|---|---|---:|---:|---|
| `67e65089337e0c18` | 21 | 1 | test.bug/harness_bug | test-registry-fixture | 18 | 6 | [job](https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873854138) |
| `ce41aa9f5a1fbfa9` | 13 | 1 | test.bug/harness_bug | test-registry-fixture | 12 | 5 | [job](https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172538016) |
| `52128313cf55b073` | 10 | 3 | unknown | _unowned_ | 1 | 7 | [job](https://github.com/canonical/k8s-snap/actions/runs/45725848029/job/139595634409) |
| `b97c55de39ca00af` | 2 | 1 | external.dependency/pypi | external-pypi | 1 | 2 | [job](https://github.com/canonical/k8s-snap/actions/runs/47232943049/job/144704808907) |
| `0114fa81ec8ad9ae` | 1 | 1 | external.dependency/artifact_service | external-artifact-service-unable | 1 | 1 | [job](https://github.com/canonical/k8s-snap/actions/runs/47000132162/job/143891232714) |
| `0e90cd6fe44a85cb` | 1 | 1 | unknown | _unowned_ | 1 | 1 | [job](https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172651379) |
| `22b857ca5e65002d` | 1 | 1 | product.bug/service_restart | product-service-restarts | 1 | 1 | [job](https://github.com/canonical/k8s-snap/actions/runs/47232943049/job/144704829233) |
| `2807cefe257bd4ca` | 1 | 1 | product.bug/join_failure | product-join-failure | 1 | 1 | [job](https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539079124) |
| `41a56805a0e2d851` | 1 | 1 | unknown | _unowned_ | 1 | 1 | [job](https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142283411225) |
| `7a4b63232208221d` | 1 | 1 | product.bug/cluster_never_ready | product-cluster-never-ready | 1 | 1 | [job](https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873384206) |
| `96e6dfc83ce1e666` | 1 | 1 | unknown | _unowned_ | 1 | 1 | [job](https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142283411385) |
| `9752a4b5da618c96` | 1 | 1 | unknown | _unowned_ | 1 | 1 | [job](https://github.com/canonical/k8s-snap/actions/runs/47000132162/job/143891206240) |
| `f286da8fcade174d` | 1 | 1 | external.dependency/github | external-github-git | 1 | 1 | [job](https://github.com/canonical/k8s-snap/actions/runs/47000132162/job/143890991904) |

## Open CI-filed issues

| Issue | What is failing | Type | Failures | Open for |
|---|---|---|---:|---|
| #3555 | `test_feature_controller`: `k8s status --wait-ready` exited 1: Error: Failed to retrieve the cluster status. | product bug | 9 | 1 day |
| #3556 | 19 tests: `tar xzvf /tmp/registry_v2.8.3_linux_amd64.tar.gz -C /bin/ r…` exited 2 | test bug | 22 | 1 day |
| #3557 | 13 tests: `tar xzvf /tmp/registry_v2.8.3_linux_arm64.tar.gz -C /bin/ r…` exited 2 | test bug | 14 | 1 day |
| #3558 | `test_join_with_custom_token_name`: `assert is_node_ready(control_node, node_name)` failed | product bug | 7 | 1 day |
| #3559 | `test_feature_upgrades_inplace`: Failed to meet condition | product bug | 83 | 1 day |
| #3560 | `test_vault_certificates`: `k8s kubectl apply -f -` exited 1: error: error validating "STDIN": error validating data: failed to download… | product bug | 4 | 1 day |
| #3561 | `test_version_upgrades`: Services have restarted more than 0 time(s): kubelet (2 restarts) | product bug | 11 | 1 day |
| #3562 | `test_version_upgrades`: Panic/segfault traces found in service logs | product bug | 51 | 1 day |

_Derived from durable facts at report time. Rollup v1._
