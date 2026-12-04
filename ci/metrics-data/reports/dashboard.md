# CI health dashboard

<!-- k8s-ci-metrics:dashboard -->

_Data through 2026-12-04 05:02 UTC. Rebuilt by the [CI metrics workflow](https://github.com/canonical/k8s-snap/actions/workflows/ci-metrics.yaml); edits to this page are overwritten._

**57 of 10,364 CI jobs failed in December 2026 (0.5%)**, down from 3.0% in November 2026.

## Failed jobs per run

The last 17 nightly and weekly runs (W = weekly). Bars are failed jobs; the line is the part no rule explains yet.

```mermaid
xychart-beta
    x-axis ["10-13", "10-14", "10-15", "10-15 W", "10-15'", "10-19", "10-19'", "10-20", "11-23", "11-24", "11-24'", "11-25", "11-26", "12-01", "12-02", "12-03", "12-04"]
    y-axis "Failed jobs"
    bar [33, 49, 57, 21, 53, 30, 46, 29, 10, 8, 19, 371, 17, 40, 3, 5, 9]
    line [1, 1, 1, 2, 1, 1, 2, 3, 3, 0, 12, 8, 9, 3, 3, 2, 6]
```

## What kind of failures (since 2026-11-04)

```mermaid
pie showData
    "Product bugs" : 362
    "Test bugs" : 65
    "Unclassified" : 46
    "External services" : 7
    "Provisioning problems" : 2
```

## Top causes (since 2026-11-04)

| Cause | Type | Jobs | Runs | Last seen | Issues | Latest |
|---|---|---:|---:|---|---|---|
| node never ready (`product-node-never-ready`) | Product bug | 219 | 1 | 2026-11-25 | [#3558](https://github.com/canonical/k8s-snap/issues/3558) | [job](https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874067026) |
| join failure (`product-join-failure`) | Product bug | 62 | 3 | 2026-12-01 | – | [job](https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284042603) |
| wait for timeout (`product-wait-for-timeout`) | Product bug | 54 | 1 | 2026-11-25 | – | [job](https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874062928) |
| _no rule yet_ | Unclassified | 46 | 8 | 2026-12-04 | – | [job](https://github.com/canonical/k8s-snap/actions/runs/47232943049/job/144704878842) |
| registry fixture (`test-registry-fixture`) | Test bug | 35 | 2 | 2026-12-01 | [#3556](https://github.com/canonical/k8s-snap/issues/3556), [#3557](https://github.com/canonical/k8s-snap/issues/3557) | [job](https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284330270) |
| missing subunit (`test-missing-subunit`) | Test bug | 24 | 5 | 2026-11-26 | – | [job](https://github.com/canonical/k8s-snap/actions/runs/45725848029/job/139605788084) |
| cluster never ready (`product-cluster-never-ready`) | Product bug | 15 | 4 | 2026-12-03 | [#3555](https://github.com/canonical/k8s-snap/issues/3555) | [job](https://github.com/canonical/k8s-snap/actions/runs/47000132162/job/143891350403) |
| feature upgrade incomplete (`product-feature-upgrade-incomplete`) | Product bug | 6 | 1 | 2026-11-25 | [#3559](https://github.com/canonical/k8s-snap/issues/3559) | [job](https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874067477) |
| snap change in progress (`test-snap-change-in-progress`) | Test bug | 6 | 3 | 2026-11-26 | – | [job](https://github.com/canonical/k8s-snap/actions/runs/45725848029/job/139595645854) |
| pypi (`external-pypi`) | External service | 3 | 2 | 2026-12-04 | – | [job](https://github.com/canonical/k8s-snap/actions/runs/47232943049/job/144704883895) |

## Open CI issues (8)

| Issue | What is failing | Type | Failures | Open for |
|---|---|---|---:|---|
| [#3555](https://github.com/canonical/k8s-snap/issues/3555) | `test_feature_controller`: `k8s status --wait-ready` exited 1: Error: Failed to retrieve the cluster status. | product bug | 9 | 1 day |
| [#3556](https://github.com/canonical/k8s-snap/issues/3556) | 19 tests: `tar xzvf /tmp/registry_v2.8.3_linux_amd64.tar.gz -C /bin/ r…` exited 2 | test bug | 22 | 1 day |
| [#3557](https://github.com/canonical/k8s-snap/issues/3557) | 13 tests: `tar xzvf /tmp/registry_v2.8.3_linux_arm64.tar.gz -C /bin/ r…` exited 2 | test bug | 14 | 1 day |
| [#3558](https://github.com/canonical/k8s-snap/issues/3558) | `test_join_with_custom_token_name`: `assert is_node_ready(control_node, node_name)` failed | product bug | 7 | 1 day |
| [#3559](https://github.com/canonical/k8s-snap/issues/3559) | `test_feature_upgrades_inplace`: Failed to meet condition | product bug | 83 | 1 day |
| [#3560](https://github.com/canonical/k8s-snap/issues/3560) | `test_vault_certificates`: `k8s kubectl apply -f -` exited 1: error: error validating "STDIN": error validating data: failed to download… | product bug | 4 | 1 day |
| [#3561](https://github.com/canonical/k8s-snap/issues/3561) | `test_version_upgrades`: Services have restarted more than 0 time(s): kubelet (2 restarts) | product bug | 11 | 1 day |
| [#3562](https://github.com/canonical/k8s-snap/issues/3562) | `test_version_upgrades`: Panic/segfault traces found in service logs | product bug | 51 | 1 day |

**Not yet filed: 61 recurring failures in 356 jobs**

| Cause | Type | Variants | Jobs | Runs | Example |
|---|---|---:|---:|---:|---|
| node never ready | product bug | 35 | 214 | 2 | [2 tests: `assert is_node_ready(control_node, node_name)` failed](https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874066516) |
| join failure | product bug | 11 | 62 | 3 | [`test_wrong_token_race`: `k8s join-cluster <redacted>` exited 1](https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874058661) |
| wait for timeout | product bug | 9 | 54 | 1 | [`test_external_etcd`: `k8s x-wait-for dns --timeout 20m` exited 1](https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874060872) |
| service restarts | product bug | 1 | 10 | 5 | [`test_version_downgrades_with_rollback`: Services have restarted more than 0 time(s): kubelet (2 restarts)](https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377274542) |
| cluster never ready | product bug | 1 | 6 | 1 | [`test_smoke`: `k8s status --wait-ready` exited 1: Error: Failed to retrieve the cluster status.](https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874065599) |
| service not active | product bug | 2 | 5 | 3 | [`test_version_upgrades`: Service kubelet should be active, but it is inactive](https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874023732) |
| cncf conformance | product bug | 1 | 3 | 1 | [`test_cncf_conformance`: 4 tests failed](https://github.com/canonical/k8s-snap/actions/runs/38724191713/job/116386101876) |
| containerd image import | product bug | 1 | 2 | 2 | [`test_containerd`: `/snap/k8s/current/bin/ctr -n k8s.io image import /tmp/nginx…` exited 1](https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377244181) |

## Dig deeper

[Full report](https://github.com/canonical/k8s-snap/blob/ci-metrics/ci/metrics-data/reports/latest.md) · [Signature catalogue](https://github.com/canonical/k8s-snap/blob/ci-metrics/ci/metrics-data/signatures/catalogue.md) · [Rules](https://github.com/canonical/k8s-snap/blob/main/ci/failure_rules.yaml)

Query the whole store in your browser (Datasette Lite, nothing to install): [all tables](https://lite.datasette.io/?sql=https%3A%2F%2Fraw.githubusercontent.com%2Fcanonical%2Fk8s-snap%2Fci-metrics%2Fci%2Fmetrics-data%2Freports%2Fexplore.sql) · [unclassified failures](https://lite.datasette.io/?sql=https%3A%2F%2Fraw.githubusercontent.com%2Fcanonical%2Fk8s-snap%2Fci-metrics%2Fci%2Fmetrics-data%2Freports%2Fexplore.sql#/data?sql=SELECT%20s.signature_id%2C%20COUNT%28%2A%29%20AS%20jobs%2C%20MAX%28r.completed_at%29%20AS%20last_seen%2C%20s.exemplar_excerpt%20FROM%20v_job_class%20v%20JOIN%20jobs%20j%20USING%20%28job_id%29%20JOIN%20runs%20r%20ON%20r.run_id%20%3D%20j.run_id%20AND%20r.attempt%20%3D%20j.attempt%20JOIN%20signatures%20s%20ON%20s.signature_id%20%3D%20j.signature_id%20WHERE%20v.failure_class%20%3D%20%27unknown%27%20GROUP%20BY%20s.signature_id%20ORDER%20BY%20jobs%20DESC) · [failures per rule](https://lite.datasette.io/?sql=https%3A%2F%2Fraw.githubusercontent.com%2Fcanonical%2Fk8s-snap%2Fci-metrics%2Fci%2Fmetrics-data%2Freports%2Fexplore.sql#/data?sql=SELECT%20COALESCE%28%20%28SELECT%20sc.rule_id%20FROM%20v_signature_class%20sc%20WHERE%20sc.signature_id%20%3D%20j.signature_id%20AND%20sc.substrate%20IN%20%28%27%2A%27%2C%20cfg.substrate%29%20ORDER%20BY%20%28sc.substrate%20%3C%3E%20%27%2A%27%29%20DESC%20LIMIT%201%29%2C%20j.router_rule_id%2C%20%27%28none%29%27%29%20AS%20rule%2C%20v.failure_class%2C%20COUNT%28%2A%29%20AS%20jobs%2C%20COUNT%28DISTINCT%20j.run_id%29%20AS%20runs%2C%20MAX%28r.completed_at%29%20AS%20last_seen%20FROM%20v_job_class%20v%20JOIN%20jobs%20j%20USING%20%28job_id%29%20JOIN%20configs%20cfg%20ON%20cfg.config_id%20%3D%20j.config_id%20JOIN%20runs%20r%20ON%20r.run_id%20%3D%20j.run_id%20AND%20r.attempt%20%3D%20j.attempt%20GROUP%20BY%20rule%2C%20v.failure_class%20ORDER%20BY%20jobs%20DESC) · [one test's history](https://lite.datasette.io/?sql=https%3A%2F%2Fraw.githubusercontent.com%2Fcanonical%2Fk8s-snap%2Fci-metrics%2Fci%2Fmetrics-data%2Freports%2Fexplore.sql#/data?sql=SELECT%20r.completed_at%2C%20t.nodeid%2C%20cfg.substrate%2C%20cfg.arch%2C%20v.failure_class%2C%20j.html_url%20FROM%20jobs%20j%20JOIN%20tests%20t%20USING%20%28test_id%29%20JOIN%20configs%20cfg%20USING%20%28config_id%29%20JOIN%20v_job_class%20v%20USING%20%28job_id%29%20JOIN%20runs%20r%20ON%20r.run_id%20%3D%20j.run_id%20AND%20r.attempt%20%3D%20j.attempt%20WHERE%20t.nodeid%20LIKE%20%27%25%27%20%7C%7C%20%3Atest%20%7C%7C%20%27%25%27%20ORDER%20BY%20r.completed_at%20DESC)
