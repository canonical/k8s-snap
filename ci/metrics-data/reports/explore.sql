BEGIN TRANSACTION;
CREATE TABLE configs (
    config_id INTEGER PRIMARY KEY,
    os        TEXT NOT NULL DEFAULT '',
    arch      TEXT NOT NULL DEFAULT '',
    channel   TEXT NOT NULL DEFAULT '',
    flavor    TEXT NOT NULL DEFAULT '',
    substrate TEXT NOT NULL DEFAULT '',
    UNIQUE (os, arch, channel, flavor, substrate)
);
INSERT INTO "configs" VALUES(39463913079077356,'ubuntu:24.04','amd64','1.32-classic/edge','','lxd');
INSERT INTO "configs" VALUES(57491155393445239,'ubuntu:26.04','arm64','1.37-classic/edge','','lxd');
INSERT INTO "configs" VALUES(59183182177401916,'ubuntu:22.04','amd64','1.32-classic/edge','','lxd');
INSERT INTO "configs" VALUES(252907129527873164,'ubuntu:26.04','amd64','latest/edge','','lxd');
INSERT INTO "configs" VALUES(307317102048245150,'ubuntu:24.04','amd64','1.33-classic/stable','','lxd');
INSERT INTO "configs" VALUES(928970396406329016,'ubuntu:24.04','amd64','1.37-classic/edge','','lxd');
INSERT INTO "configs" VALUES(1091233360163381197,'ubuntu:26.04','amd64','1.33-classic/edge','','lxd');
INSERT INTO "configs" VALUES(1400677618049810108,'ubuntu:22.04','arm64','latest/edge','','lxd');
INSERT INTO "configs" VALUES(1779583852524739363,'ubuntu:22.04','amd64','1.36-classic/stable','','lxd');
INSERT INTO "configs" VALUES(1847388962245827946,'ubuntu:22.04','arm64','1.35-classic/edge','','lxd');
INSERT INTO "configs" VALUES(1927591458741402256,'ubuntu:24.04','amd64','1.35-classic/stable','','lxd');
INSERT INTO "configs" VALUES(1939769318328537906,'ubuntu:24.04','amd64','1.36-classic/edge','','lxd');
INSERT INTO "configs" VALUES(2127289629844622228,'ubuntu:24.04','amd64','1.32-classic/stable','','lxd');
INSERT INTO "configs" VALUES(2229591086643684489,'ubuntu:22.04','arm64','1.33-classic/edge','','lxd');
INSERT INTO "configs" VALUES(2370221460648390218,'ubuntu:24.04','amd64','1.36-classic/stable','','lxd');
INSERT INTO "configs" VALUES(2520285257889381072,'ubuntu:22.04','amd64','1.35-classic/edge','','lxd');
INSERT INTO "configs" VALUES(2550693840202043947,'noble','amd64','latest/edge','','multipass');
INSERT INTO "configs" VALUES(2629401735963515257,'ubuntu:26.04','amd64','1.32-classic/edge','','lxd');
INSERT INTO "configs" VALUES(3106246734259514331,'ubuntu:24.04','amd64','1.35-classic/edge','','lxd');
INSERT INTO "configs" VALUES(3343702969574093153,'ubuntu:22.04','arm64','1.32-classic/edge','','lxd');
INSERT INTO "configs" VALUES(3402193015511252103,'ubuntu:24.04','amd64','1.34-classic/stable','','lxd');
INSERT INTO "configs" VALUES(3585026357146120001,'ubuntu:26.04','amd64','1.37-classic/edge','','lxd');
INSERT INTO "configs" VALUES(3628193709813989487,'ubuntu:22.04','amd64','1.35-classic/stable','','lxd');
INSERT INTO "configs" VALUES(3745192708673609637,'ubuntu:24.04','amd64','1.33-classic/edge','','lxd');
INSERT INTO "configs" VALUES(3763721250379841717,'','','','','lxd');
INSERT INTO "configs" VALUES(4038154381470776859,'ubuntu:26.04','amd64','1.33-classic/stable','','lxd');
INSERT INTO "configs" VALUES(4092075405651333149,'','arm64','latest/edge','','lxd');
INSERT INTO "configs" VALUES(4155582108884002727,'ubuntu:26.04','amd64','1.35-classic/stable','','lxd');
INSERT INTO "configs" VALUES(4297562881687072844,'ubuntu:26.04','amd64','1.36-classic/edge','','lxd');
INSERT INTO "configs" VALUES(4305126623212367549,'ubuntu:24.04','arm64','1.35-classic/edge','','lxd');
INSERT INTO "configs" VALUES(4695633580312792876,'','arm64','','','');
INSERT INTO "configs" VALUES(4861522181507758756,'ubuntu:24.04','arm64','1.37-classic/edge','','lxd');
INSERT INTO "configs" VALUES(4902742081088129638,'ubuntu:26.04','amd64','1.36-classic/stable','','lxd');
INSERT INTO "configs" VALUES(5008331583213847611,'ubuntu:22.04','amd64','1.37-classic/edge','','lxd');
INSERT INTO "configs" VALUES(5021361477786912939,'ubuntu:24.04','arm64','1.33-classic/edge','','lxd');
INSERT INTO "configs" VALUES(5245692204659922052,'ubuntu:24.04','arm64','1.32-classic/edge','','lxd');
INSERT INTO "configs" VALUES(5272601827007986976,'ubuntu:24.04','arm64','1.36-classic/edge','','lxd');
INSERT INTO "configs" VALUES(5486988883917688915,'ubuntu:26.04','arm64','1.34-classic/edge','','lxd');
INSERT INTO "configs" VALUES(5556432238529917213,'ubuntu:26.04','arm64','1.33-classic/edge','','lxd');
INSERT INTO "configs" VALUES(5980816056462601041,'ubuntu:22.04','amd64','latest/edge','','lxd');
INSERT INTO "configs" VALUES(6285576038704721757,'','amd64','','','');
INSERT INTO "configs" VALUES(6502456178535068011,'ubuntu:22.04','amd64','1.32-classic/stable','','lxd');
INSERT INTO "configs" VALUES(6587359407658800065,'ubuntu:22.04','amd64','1.33-classic/edge','','lxd');
INSERT INTO "configs" VALUES(6683147435384183865,'ubuntu:22.04','amd64','1.37-classic/stable','','lxd');
INSERT INTO "configs" VALUES(6755561279783288489,'ubuntu:22.04','amd64','1.33-classic/stable','','lxd');
INSERT INTO "configs" VALUES(6876558505920354276,'ubuntu:26.04','amd64','1.34-classic/stable','','lxd');
INSERT INTO "configs" VALUES(7011107965064077919,'ubuntu:22.04','amd64','1.36-classic/edge','','lxd');
INSERT INTO "configs" VALUES(7030317622236259600,'ubuntu:24.04','amd64','1.34-classic/edge','','lxd');
INSERT INTO "configs" VALUES(7205917354559600615,'','amd64','latest/edge','','lxd');
INSERT INTO "configs" VALUES(7350911824152760869,'ubuntu:26.04','arm64','1.32-classic/edge','','lxd');
INSERT INTO "configs" VALUES(7353609852708904873,'ubuntu:26.04','amd64','1.37-classic/stable','','lxd');
INSERT INTO "configs" VALUES(7424053804413737566,'ubuntu:24.04','arm64','1.34-classic/edge','','lxd');
INSERT INTO "configs" VALUES(7548057081016589128,'ubuntu:22.04','arm64','1.37-classic/edge','','lxd');
INSERT INTO "configs" VALUES(7591004629883704910,'ubuntu:26.04','amd64','1.34-classic/edge','','lxd');
INSERT INTO "configs" VALUES(7596240380327380732,'ubuntu:22.04','amd64','1.34-classic/stable','','lxd');
INSERT INTO "configs" VALUES(7842329448642706937,'ubuntu:26.04','arm64','latest/edge','','lxd');
INSERT INTO "configs" VALUES(7941391798915017893,'ubuntu:22.04','arm64','1.34-classic/edge','','lxd');
INSERT INTO "configs" VALUES(7988720352579174466,'ubuntu:24.04','arm64','latest/edge','','lxd');
INSERT INTO "configs" VALUES(8021238233161230949,'ubuntu:22.04','arm64','1.36-classic/edge','','lxd');
INSERT INTO "configs" VALUES(8175600839354935094,'','','','','');
INSERT INTO "configs" VALUES(8220957159329979319,'jammy','amd64','latest/edge','','multipass');
INSERT INTO "configs" VALUES(8257338556929292758,'ubuntu:26.04','arm64','1.36-classic/edge','','lxd');
INSERT INTO "configs" VALUES(8422849808202953681,'ubuntu:26.04','arm64','1.35-classic/edge','','lxd');
INSERT INTO "configs" VALUES(8595485535314956053,'ubuntu:26.04','amd64','1.32-classic/stable','','lxd');
INSERT INTO "configs" VALUES(8644005367960536592,'ubuntu:24.04','amd64','latest/edge','','lxd');
INSERT INTO "configs" VALUES(8674595619230192579,'ubuntu:24.04','amd64','1.37-classic/stable','','lxd');
INSERT INTO "configs" VALUES(8929005144597117276,'ubuntu:26.04','amd64','1.35-classic/edge','','lxd');
INSERT INTO "configs" VALUES(9022218679442163638,'ubuntu:22.04','amd64','1.34-classic/edge','','lxd');
CREATE TABLE issues (
    claim_id     INTEGER PRIMARY KEY,
    signature_id TEXT NOT NULL REFERENCES signatures ON DELETE CASCADE,
    substrate    TEXT NOT NULL DEFAULT '*',
    idempotency_key TEXT NOT NULL UNIQUE,
    issue_number INTEGER,
    issue_state  TEXT NOT NULL,
    claimed_at TEXT NOT NULL,
    opened_at TEXT, closed_at TEXT, closed_reason TEXT,
    fixed_at_sha TEXT,
    reopened_count INTEGER NOT NULL DEFAULT 0,
    post_attempts  INTEGER NOT NULL DEFAULT 0,
    last_comment_at TEXT,
    last_reported_occurrences INTEGER NOT NULL DEFAULT 0,
    occurrences_at_open INTEGER,
    opened_by_ruleset_version INTEGER,
    CHECK (issue_state IN ('claiming','open','closed','failed')),
    CHECK (issue_state IN ('claiming','failed') OR issue_number IS NOT NULL)
);
INSERT INTO "issues" VALUES(1,'7a4b63232208221d','lxd','7a4b63232208221d:lxd',3555,'open','2026-12-03T13:37:49.726889+00:00','2026-12-03T13:37:49.726889+00:00',NULL,NULL,NULL,0,1,NULL,9,9,5);
INSERT INTO "issues" VALUES(2,'67e65089337e0c18','lxd','67e65089337e0c18:lxd',3556,'open','2026-12-03T13:37:49.726889+00:00','2026-12-03T13:37:49.726889+00:00',NULL,NULL,NULL,0,1,NULL,22,22,5);
INSERT INTO "issues" VALUES(3,'ce41aa9f5a1fbfa9','lxd','ce41aa9f5a1fbfa9:lxd',3557,'open','2026-12-03T13:37:49.726889+00:00','2026-12-03T13:37:49.726889+00:00',NULL,NULL,NULL,0,1,NULL,14,14,5);
INSERT INTO "issues" VALUES(4,'cbb87f101d781266','lxd','cbb87f101d781266:lxd',3558,'open','2026-12-03T13:55:40.286920+00:00','2026-12-03T13:55:40.286920+00:00',NULL,NULL,NULL,0,1,NULL,7,7,5);
INSERT INTO "issues" VALUES(5,'da6ba7b982998d76','lxd','da6ba7b982998d76:lxd',3559,'open','2026-12-03T13:55:40.286920+00:00','2026-12-03T13:55:40.286920+00:00',NULL,NULL,NULL,0,1,NULL,83,83,5);
INSERT INTO "issues" VALUES(6,'31bad0ec48a537c6','lxd','31bad0ec48a537c6:lxd',3560,'open','2026-12-03T13:55:40.286920+00:00','2026-12-03T13:55:40.286920+00:00',NULL,NULL,NULL,0,1,NULL,4,4,5);
INSERT INTO "issues" VALUES(7,'7296136bc38d37ff','lxd','7296136bc38d37ff:lxd',3561,'open','2026-12-03T13:55:40.286920+00:00','2026-12-03T13:55:40.286920+00:00',NULL,NULL,NULL,0,1,NULL,11,11,5);
INSERT INTO "issues" VALUES(8,'b2fdc843a67d0cf8','lxd','b2fdc843a67d0cf8:lxd',3562,'open','2026-12-03T13:55:40.286920+00:00','2026-12-03T13:55:40.286920+00:00',NULL,NULL,NULL,0,1,NULL,51,51,5);
CREATE TABLE job_excerpts (
    job_id INTEGER PRIMARY KEY REFERENCES jobs ON DELETE CASCADE,
    excerpt TEXT NOT NULL,
    source  TEXT NOT NULL,
    extractor_version INTEGER NOT NULL
);
INSERT INTO "job_excerpts" VALUES(144704774499,'File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 253, in test_version_downgrades_with_rollback
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 382, in __call__
    result = fn(*args, **kwargs)
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 176, in _exec
    raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''{\n    "apiVersion": "v1",\n    "items": [\n        {\n            "apiVersion": "k8sd.io/v1alpha",\n            "kind": "Upgrade",\n            "metadata": {\n                "creationTimestamp": "2026-12-04T03:11:46Z",\n                "generation": 1,\n                "name": "cluster-upgrade-to-k8s-1.35.11-rev-6109",\n                "resourceVersion": "6132",\n                "uid": "ed58e966-37bd-4e4f-b1b3-d3f63f27c039"\n            },\n            "status": {\n                "phase": "FeatureUpgrade",...[truncated 1271 chars]...eVersion": "4309",\n                "uid": "56999d41-1334-4a42-bf75-272b433e8122"\n            },\n            "status": {\n                "phase": "Completed",\n                "strategy": "InPlace",\n                "upgradedNodes": [\n                    "k8s-integration-2-282d36",\n                    "k8s-integration-3-be63dc",\n                    "k8s-integration-4-60fa0b"\n                ]\n            }\n        }\n    ],\n    "kind": "List",\n    "metadata": {\n        "resourceVersion": ""\n    }\n}\n'' stderr=''''','failures-block',4);
INSERT INTO "job_excerpts" VALUES(144704788533,'File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 253, in test_version_downgrades_with_rollback
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 382, in __call__
    result = fn(*args, **kwargs)
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 176, in _exec
    raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''{\n    "apiVersion": "v1",\n    "items": [\n        {\n            "apiVersion": "k8sd.io/v1alpha",\n            "kind": "Upgrade",\n            "metadata": {\n                "creationTimestamp": "2026-12-04T01:56:24Z",\n                "generation": 1,\n                "name": "cluster-upgrade-to-k8s-1.35.11-rev-6109",\n                "resourceVersion": "5855",\n                "uid": "ba3cb896-cc88-423b-8dc7-aef71c1acdb3"\n            },\n            "status": {\n                "phase": "FeatureUpgrade",...[truncated 1271 chars]...eVersion": "3988",\n                "uid": "d906d79b-2b68-44ed-b9b7-122b3187ae8c"\n            },\n            "status": {\n                "phase": "Completed",\n                "strategy": "InPlace",\n                "upgradedNodes": [\n                    "k8s-integration-2-9a82c1",\n                    "k8s-integration-3-9b99f0",\n                    "k8s-integration-4-bd5601"\n                ]\n            }\n        }\n    ],\n    "kind": "List",\n    "metadata": {\n        "resourceVersion": ""\n    }\n}\n'' stderr=''''','failures-block',4);
INSERT INTO "job_excerpts" VALUES(144704795888,'File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 253, in test_version_downgrades_with_rollback
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 382, in __call__
    result = fn(*args, **kwargs)
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 176, in _exec
    raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''{\n    "apiVersion": "v1",\n    "items": [\n        {\n            "apiVersion": "k8sd.io/v1alpha",\n            "kind": "Upgrade",\n            "metadata": {\n                "creationTimestamp": "2026-12-04T01:49:03Z",\n                "generation": 1,\n                "name": "cluster-upgrade-to-k8s-1.35.10-rev-5939",\n                "resourceVersion": "5628",\n                "uid": "31d8910f-9243-4e08-96d5-2359f9191d05"\n            },\n            "status": {\n                "phase": "FeatureUpgrade",...[truncated 1271 chars]...eVersion": "4126",\n                "uid": "651997a8-f626-44af-ab25-336b8d3159c1"\n            },\n            "status": {\n                "phase": "Completed",\n                "strategy": "InPlace",\n                "upgradedNodes": [\n                    "k8s-integration-2-254b82",\n                    "k8s-integration-3-4cf467",\n                    "k8s-integration-4-fd20d8"\n                ]\n            }\n        }\n    ],\n    "kind": "List",\n    "metadata": {\n        "resourceVersion": ""\n    }\n}\n'' stderr=''''','failures-block',4);
INSERT INTO "job_excerpts" VALUES(144704802724,'File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 253, in test_version_downgrades_with_rollback
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 382, in __call__
    result = fn(*args, **kwargs)
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 176, in _exec
    raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''{\n    "apiVersion": "v1",\n    "items": [\n        {\n            "apiVersion": "k8sd.io/v1alpha",\n            "kind": "Upgrade",\n            "metadata": {\n                "creationTimestamp": "2026-12-04T02:22:19Z",\n                "generation": 1,\n                "name": "cluster-upgrade-to-k8s-1.35.11-rev-6109",\n                "resourceVersion": "5593",\n                "uid": "c32a81b3-316f-405f-9a87-e79cdbed1b40"\n            },\n            "status": {\n                "phase": "FeatureUpgrade",...[truncated 1271 chars]...eVersion": "3881",\n                "uid": "05a269af-630f-4785-848e-41cf3cf12f75"\n            },\n            "status": {\n                "phase": "Completed",\n                "strategy": "InPlace",\n                "upgradedNodes": [\n                    "k8s-integration-2-518ac7",\n                    "k8s-integration-3-4a3666",\n                    "k8s-integration-4-2d432d"\n                ]\n            }\n        }\n    ],\n    "kind": "List",\n    "metadata": {\n        "resourceVersion": ""\n    }\n}\n'' stderr=''''','failures-block',4);
INSERT INTO "job_excerpts" VALUES(144704808907,'##[error]ERROR: Could not install packages due to an OSError: HTTPSConnectionPool(host=''files.pythonhosted.org'', port=443): Max retries exceeded with url: /packages/07/25/ee8c38ae72d66b844ce8eb9711ba905dba21ca1a8a0c960057c41cd23337/pip-26.3-py3-none-any.whl.metadata (Caused by SSLError(SSLEOFError(8, ''[SSL: UNEXPECTED_EOF_WHILE_READING] EOF occurred in violation of protocol (_ssl.c:1011)'')))','error-marker',4);
INSERT INTO "job_excerpts" VALUES(144704829233,'  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_smoke.py", line 129, in test_smoke
    util.check_service_restarts(instance)
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 1973, in check_service_restarts
    not violations
AssertionError: Services have restarted more than 0 time(s): kube-controller-manager (1 restarts), kube-scheduler (1 restarts)','failures-block',4);
INSERT INTO "job_excerpts" VALUES(144704861273,'File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 253, in test_version_downgrades_with_rollback
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 382, in __call__
    result = fn(*args, **kwargs)
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 176, in _exec
    raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''{\n    "apiVersion": "v1",\n    "items": [\n        {\n            "apiVersion": "k8sd.io/v1alpha",\n            "kind": "Upgrade",\n            "metadata": {\n                "creationTimestamp": "2026-12-04T01:54:13Z",\n                "generation": 1,\n                "name": "cluster-upgrade-to-k8s-1.35.11-rev-6114",\n                "resourceVersion": "6448",\n                "uid": "cc86dab5-bdea-4cad-9250-8f8f694f957e"\n            },\n            "status": {\n                "phase": "FeatureUpgrade",...[truncated 1271 chars]...eVersion": "4982",\n                "uid": "3125147a-d53a-495d-a1d2-83e9770e9272"\n            },\n            "status": {\n                "phase": "Completed",\n                "strategy": "InPlace",\n                "upgradedNodes": [\n                    "k8s-integration-2-7f9b1d",\n                    "k8s-integration-3-314cca",\n                    "k8s-integration-4-a6be3e"\n                ]\n            }\n        }\n    ],\n    "kind": "List",\n    "metadata": {\n        "resourceVersion": ""\n    }\n}\n'' stderr=''''','failures-block',4);
INSERT INTO "job_excerpts" VALUES(144704878842,'File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 253, in test_version_downgrades_with_rollback
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 382, in __call__
    result = fn(*args, **kwargs)
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 176, in _exec
    raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''{\n    "apiVersion": "v1",\n    "items": [\n        {\n            "apiVersion": "k8sd.io/v1alpha",\n            "kind": "Upgrade",\n            "metadata": {\n                "creationTimestamp": "2026-12-04T02:06:29Z",\n                "generation": 1,\n                "name": "cluster-upgrade-to-k8s-1.35.11-rev-6114",\n                "resourceVersion": "5849",\n                "uid": "d7b917e7-e8cf-4332-bd16-8fb99504f40e"\n            },\n            "status": {\n                "phase": "FeatureUpgrade",...[truncated 1271 chars]...eVersion": "4368",\n                "uid": "6d645c8f-db85-4450-b7d9-e3f5a4a99030"\n            },\n            "status": {\n                "phase": "Completed",\n                "strategy": "InPlace",\n                "upgradedNodes": [\n                    "k8s-integration-2-1a1872",\n                    "k8s-integration-3-e1c653",\n                    "k8s-integration-4-fc850c"\n                ]\n            }\n        }\n    ],\n    "kind": "List",\n    "metadata": {\n        "resourceVersion": ""\n    }\n}\n'' stderr=''''','failures-block',4);
INSERT INTO "job_excerpts" VALUES(144704883895,'##[error]ERROR: Could not install packages due to an OSError: HTTPSConnectionPool(host=''files.pythonhosted.org'', port=443): Max retries exceeded with url: /packages/07/25/ee8c38ae72d66b844ce8eb9711ba905dba21ca1a8a0c960057c41cd23337/pip-26.3-py3-none-any.whl.metadata (Caused by SSLError(SSLEOFError(8, ''[SSL: UNEXPECTED_EOF_WHILE_READING] EOF occurred in violation of protocol (_ssl.c:1011)'')))','error-marker',4);
CREATE TABLE job_steps (
    job_id INTEGER NOT NULL REFERENCES jobs ON DELETE CASCADE,
    number INTEGER NOT NULL,
    name TEXT NOT NULL,
    conclusion TEXT,
    duration_s REAL,
    PRIMARY KEY (job_id, number)
);
INSERT INTO "job_steps" VALUES(144704774499,1,'Set up job','success',9.0);
INSERT INTO "job_steps" VALUES(144704774499,2,'Set up runner','success',2.0);
INSERT INTO "job_steps" VALUES(144704774499,3,'Node Cleanup','success',1.0);
INSERT INTO "job_steps" VALUES(144704774499,4,'Check out code','success',7.0);
INSERT INTO "job_steps" VALUES(144704774499,5,'Check out CI tooling','success',3.0);
INSERT INTO "job_steps" VALUES(144704774499,6,'Setup Python','success',18.0);
INSERT INTO "job_steps" VALUES(144704774499,7,'Retry Setup Python','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704774499,8,'Download k8s-snap','success',14.0);
INSERT INTO "job_steps" VALUES(144704774499,9,'Setup LXD','success',33.0);
INSERT INTO "job_steps" VALUES(144704774499,10,'Cleanup LXD after failure','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704774499,11,'Retry Setup LXD','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704774499,12,'Setup Multipass','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704774499,13,'Install tox','success',18.0);
INSERT INTO "job_steps" VALUES(144704774499,14,'Generate names for step and artifacts','success',0.0);
INSERT INTO "job_steps" VALUES(144704774499,15,'Collect run context','success',0.0);
INSERT INTO "job_steps" VALUES(144704774499,16,'Run test_version_downgrades_with_rollback','failure',1890.0);
INSERT INTO "job_steps" VALUES(144704774499,17,'Report failure context','success',0.0);
INSERT INTO "job_steps" VALUES(144704774499,18,'Prepare inspection reports','success',1.0);
INSERT INTO "job_steps" VALUES(144704774499,19,'Upload inspection report artifact','success',2.0);
INSERT INTO "job_steps" VALUES(144704774499,20,'Upload CNCF conformance report artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704774499,21,'Generate HTML test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704774499,22,'Upload html test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704774499,23,'Upload test metadata','success',1.0);
INSERT INTO "job_steps" VALUES(144704774499,24,'Upload result artifact','success',2.0);
INSERT INTO "job_steps" VALUES(144704774499,25,'Retry upload result artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704774499,48,'Post Setup Python','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704774499,49,'Post Check out CI tooling','success',1.0);
INSERT INTO "job_steps" VALUES(144704774499,50,'Post Check out code','success',0.0);
INSERT INTO "job_steps" VALUES(144704774499,51,'Complete job','success',0.0);
INSERT INTO "job_steps" VALUES(144704788533,1,'Set up job','success',16.0);
INSERT INTO "job_steps" VALUES(144704788533,2,'Set up runner','success',6.0);
INSERT INTO "job_steps" VALUES(144704788533,3,'Node Cleanup','success',0.0);
INSERT INTO "job_steps" VALUES(144704788533,4,'Check out code','success',2.0);
INSERT INTO "job_steps" VALUES(144704788533,5,'Check out CI tooling','success',2.0);
INSERT INTO "job_steps" VALUES(144704788533,6,'Setup Python','success',8.0);
INSERT INTO "job_steps" VALUES(144704788533,7,'Retry Setup Python','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704788533,8,'Download k8s-snap','success',14.0);
INSERT INTO "job_steps" VALUES(144704788533,9,'Setup LXD','success',27.0);
INSERT INTO "job_steps" VALUES(144704788533,10,'Cleanup LXD after failure','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704788533,11,'Retry Setup LXD','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704788533,12,'Setup Multipass','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704788533,13,'Install tox','success',9.0);
INSERT INTO "job_steps" VALUES(144704788533,14,'Generate names for step and artifacts','success',0.0);
INSERT INTO "job_steps" VALUES(144704788533,15,'Collect run context','success',0.0);
INSERT INTO "job_steps" VALUES(144704788533,16,'Run test_version_downgrades_with_rollback','failure',1764.0);
INSERT INTO "job_steps" VALUES(144704788533,17,'Report failure context','success',0.0);
INSERT INTO "job_steps" VALUES(144704788533,18,'Prepare inspection reports','success',1.0);
INSERT INTO "job_steps" VALUES(144704788533,19,'Upload inspection report artifact','success',3.0);
INSERT INTO "job_steps" VALUES(144704788533,20,'Upload CNCF conformance report artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704788533,21,'Generate HTML test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704788533,22,'Upload html test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704788533,23,'Upload test metadata','success',0.0);
INSERT INTO "job_steps" VALUES(144704788533,24,'Upload result artifact','success',2.0);
INSERT INTO "job_steps" VALUES(144704788533,25,'Retry upload result artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704788533,48,'Post Setup Python','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704788533,49,'Post Check out CI tooling','success',0.0);
INSERT INTO "job_steps" VALUES(144704788533,50,'Post Check out code','success',1.0);
INSERT INTO "job_steps" VALUES(144704788533,51,'Complete job','success',0.0);
INSERT INTO "job_steps" VALUES(144704795888,1,'Set up job','success',4.0);
INSERT INTO "job_steps" VALUES(144704795888,2,'Set up runner','success',21.0);
INSERT INTO "job_steps" VALUES(144704795888,3,'Node Cleanup','success',0.0);
INSERT INTO "job_steps" VALUES(144704795888,4,'Check out code','success',3.0);
INSERT INTO "job_steps" VALUES(144704795888,5,'Check out CI tooling','success',1.0);
INSERT INTO "job_steps" VALUES(144704795888,6,'Setup Python','success',11.0);
INSERT INTO "job_steps" VALUES(144704795888,7,'Retry Setup Python','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704795888,8,'Download k8s-snap','success',7.0);
INSERT INTO "job_steps" VALUES(144704795888,9,'Setup LXD','success',24.0);
INSERT INTO "job_steps" VALUES(144704795888,10,'Cleanup LXD after failure','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704795888,11,'Retry Setup LXD','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704795888,12,'Setup Multipass','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704795888,13,'Install tox','success',15.0);
INSERT INTO "job_steps" VALUES(144704795888,14,'Generate names for step and artifacts','success',1.0);
INSERT INTO "job_steps" VALUES(144704795888,15,'Collect run context','success',0.0);
INSERT INTO "job_steps" VALUES(144704795888,16,'Run test_version_downgrades_with_rollback','failure',1670.0);
INSERT INTO "job_steps" VALUES(144704795888,17,'Report failure context','success',0.0);
INSERT INTO "job_steps" VALUES(144704795888,18,'Prepare inspection reports','success',0.0);
INSERT INTO "job_steps" VALUES(144704795888,19,'Upload inspection report artifact','success',3.0);
INSERT INTO "job_steps" VALUES(144704795888,20,'Upload CNCF conformance report artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704795888,21,'Generate HTML test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704795888,22,'Upload html test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704795888,23,'Upload test metadata','success',0.0);
INSERT INTO "job_steps" VALUES(144704795888,24,'Upload result artifact','success',3.0);
INSERT INTO "job_steps" VALUES(144704795888,25,'Retry upload result artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704795888,48,'Post Setup Python','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704795888,49,'Post Check out CI tooling','success',0.0);
INSERT INTO "job_steps" VALUES(144704795888,50,'Post Check out code','success',0.0);
INSERT INTO "job_steps" VALUES(144704795888,51,'Complete job','success',1.0);
INSERT INTO "job_steps" VALUES(144704802724,1,'Set up job','success',5.0);
INSERT INTO "job_steps" VALUES(144704802724,2,'Set up runner','success',17.0);
INSERT INTO "job_steps" VALUES(144704802724,3,'Node Cleanup','success',0.0);
INSERT INTO "job_steps" VALUES(144704802724,4,'Check out code','success',2.0);
INSERT INTO "job_steps" VALUES(144704802724,5,'Check out CI tooling','success',2.0);
INSERT INTO "job_steps" VALUES(144704802724,6,'Setup Python','success',8.0);
INSERT INTO "job_steps" VALUES(144704802724,7,'Retry Setup Python','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704802724,8,'Download k8s-snap','success',15.0);
INSERT INTO "job_steps" VALUES(144704802724,9,'Setup LXD','success',30.0);
INSERT INTO "job_steps" VALUES(144704802724,10,'Cleanup LXD after failure','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704802724,11,'Retry Setup LXD','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704802724,12,'Setup Multipass','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704802724,13,'Install tox','success',7.0);
INSERT INTO "job_steps" VALUES(144704802724,14,'Generate names for step and artifacts','success',0.0);
INSERT INTO "job_steps" VALUES(144704802724,15,'Collect run context','success',1.0);
INSERT INTO "job_steps" VALUES(144704802724,16,'Run test_version_downgrades_with_rollback','failure',1657.0);
INSERT INTO "job_steps" VALUES(144704802724,17,'Report failure context','success',1.0);
INSERT INTO "job_steps" VALUES(144704802724,18,'Prepare inspection reports','success',0.0);
INSERT INTO "job_steps" VALUES(144704802724,19,'Upload inspection report artifact','success',3.0);
INSERT INTO "job_steps" VALUES(144704802724,20,'Upload CNCF conformance report artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704802724,21,'Generate HTML test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704802724,22,'Upload html test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704802724,23,'Upload test metadata','success',0.0);
INSERT INTO "job_steps" VALUES(144704802724,24,'Upload result artifact','success',2.0);
INSERT INTO "job_steps" VALUES(144704802724,25,'Retry upload result artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704802724,48,'Post Setup Python','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704802724,49,'Post Check out CI tooling','success',0.0);
INSERT INTO "job_steps" VALUES(144704802724,50,'Post Check out code','success',1.0);
INSERT INTO "job_steps" VALUES(144704802724,51,'Complete job','success',0.0);
INSERT INTO "job_steps" VALUES(144704808907,1,'Set up job','success',5.0);
INSERT INTO "job_steps" VALUES(144704808907,2,'Set up runner','success',16.0);
INSERT INTO "job_steps" VALUES(144704808907,3,'Node Cleanup','success',1.0);
INSERT INTO "job_steps" VALUES(144704808907,4,'Check out code','success',2.0);
INSERT INTO "job_steps" VALUES(144704808907,5,'Check out CI tooling','success',3.0);
INSERT INTO "job_steps" VALUES(144704808907,6,'Setup Python','success',81.0);
INSERT INTO "job_steps" VALUES(144704808907,7,'Retry Setup Python','failure',31.0);
INSERT INTO "job_steps" VALUES(144704808907,8,'Download k8s-snap','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704808907,9,'Setup LXD','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704808907,10,'Cleanup LXD after failure','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704808907,11,'Retry Setup LXD','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704808907,12,'Setup Multipass','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704808907,13,'Install tox','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704808907,14,'Generate names for step and artifacts','success',0.0);
INSERT INTO "job_steps" VALUES(144704808907,15,'Collect run context','success',0.0);
INSERT INTO "job_steps" VALUES(144704808907,16,'Run test_version_downgrades_with_rollback','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704808907,17,'Report failure context','success',0.0);
INSERT INTO "job_steps" VALUES(144704808907,18,'Prepare inspection reports','success',0.0);
INSERT INTO "job_steps" VALUES(144704808907,19,'Upload inspection report artifact','success',2.0);
INSERT INTO "job_steps" VALUES(144704808907,20,'Upload CNCF conformance report artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704808907,21,'Generate HTML test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704808907,22,'Upload html test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704808907,23,'Upload test metadata','success',0.0);
INSERT INTO "job_steps" VALUES(144704808907,24,'Upload result artifact','success',3.0);
INSERT INTO "job_steps" VALUES(144704808907,25,'Retry upload result artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704808907,47,'Post Retry Setup Python','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704808907,48,'Post Setup Python','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704808907,49,'Post Check out CI tooling','success',0.0);
INSERT INTO "job_steps" VALUES(144704808907,50,'Post Check out code','success',1.0);
INSERT INTO "job_steps" VALUES(144704808907,51,'Complete job','success',0.0);
INSERT INTO "job_steps" VALUES(144704829233,1,'Set up job','success',4.0);
INSERT INTO "job_steps" VALUES(144704829233,2,'Node Cleanup','success',83.0);
INSERT INTO "job_steps" VALUES(144704829233,3,'Check out code','success',2.0);
INSERT INTO "job_steps" VALUES(144704829233,4,'Check out CI tooling','success',1.0);
INSERT INTO "job_steps" VALUES(144704829233,5,'Setup Python','success',0.0);
INSERT INTO "job_steps" VALUES(144704829233,6,'Retry Setup Python','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704829233,7,'Download k8s-snap','success',8.0);
INSERT INTO "job_steps" VALUES(144704829233,8,'Setup LXD','success',45.0);
INSERT INTO "job_steps" VALUES(144704829233,9,'Cleanup LXD after failure','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704829233,10,'Retry Setup LXD','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704829233,11,'Setup Multipass','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704829233,12,'Install tox','success',21.0);
INSERT INTO "job_steps" VALUES(144704829233,13,'Generate names for step and artifacts','success',0.0);
INSERT INTO "job_steps" VALUES(144704829233,14,'Collect run context','success',0.0);
INSERT INTO "job_steps" VALUES(144704829233,15,'Run test_smoke','failure',555.0);
INSERT INTO "job_steps" VALUES(144704829233,16,'Report failure context','success',1.0);
INSERT INTO "job_steps" VALUES(144704829233,17,'Prepare inspection reports','success',0.0);
INSERT INTO "job_steps" VALUES(144704829233,18,'Upload inspection report artifact','success',1.0);
INSERT INTO "job_steps" VALUES(144704829233,19,'Upload CNCF conformance report artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704829233,20,'Generate HTML test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704829233,21,'Upload html test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704829233,22,'Upload test metadata','success',0.0);
INSERT INTO "job_steps" VALUES(144704829233,23,'Upload result artifact','success',1.0);
INSERT INTO "job_steps" VALUES(144704829233,24,'Retry upload result artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704829233,46,'Post Setup Python','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704829233,47,'Post Check out CI tooling','success',1.0);
INSERT INTO "job_steps" VALUES(144704829233,48,'Post Check out code','success',0.0);
INSERT INTO "job_steps" VALUES(144704829233,49,'Complete job','success',0.0);
INSERT INTO "job_steps" VALUES(144704861273,1,'Set up job','success',6.0);
INSERT INTO "job_steps" VALUES(144704861273,2,'Set up runner','success',20.0);
INSERT INTO "job_steps" VALUES(144704861273,3,'Node Cleanup','success',0.0);
INSERT INTO "job_steps" VALUES(144704861273,4,'Check out code','success',4.0);
INSERT INTO "job_steps" VALUES(144704861273,5,'Check out CI tooling','success',2.0);
INSERT INTO "job_steps" VALUES(144704861273,6,'Setup Python','success',9.0);
INSERT INTO "job_steps" VALUES(144704861273,7,'Retry Setup Python','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704861273,8,'Download k8s-snap','success',5.0);
INSERT INTO "job_steps" VALUES(144704861273,9,'Setup LXD','success',24.0);
INSERT INTO "job_steps" VALUES(144704861273,10,'Cleanup LXD after failure','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704861273,11,'Retry Setup LXD','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704861273,12,'Setup Multipass','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704861273,13,'Install tox','success',17.0);
INSERT INTO "job_steps" VALUES(144704861273,14,'Generate names for step and artifacts','success',0.0);
INSERT INTO "job_steps" VALUES(144704861273,15,'Collect run context','success',0.0);
INSERT INTO "job_steps" VALUES(144704861273,16,'Run test_version_downgrades_with_rollback','failure',1781.0);
INSERT INTO "job_steps" VALUES(144704861273,17,'Report failure context','success',0.0);
INSERT INTO "job_steps" VALUES(144704861273,18,'Prepare inspection reports','success',0.0);
INSERT INTO "job_steps" VALUES(144704861273,19,'Upload inspection report artifact','success',4.0);
INSERT INTO "job_steps" VALUES(144704861273,20,'Upload CNCF conformance report artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704861273,21,'Generate HTML test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704861273,22,'Upload html test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704861273,23,'Upload test metadata','success',0.0);
INSERT INTO "job_steps" VALUES(144704861273,24,'Upload result artifact','success',3.0);
INSERT INTO "job_steps" VALUES(144704861273,25,'Retry upload result artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704861273,48,'Post Setup Python','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704861273,49,'Post Check out CI tooling','success',0.0);
INSERT INTO "job_steps" VALUES(144704861273,50,'Post Check out code','success',1.0);
INSERT INTO "job_steps" VALUES(144704861273,51,'Complete job','success',0.0);
INSERT INTO "job_steps" VALUES(144704878842,1,'Set up job','success',18.0);
INSERT INTO "job_steps" VALUES(144704878842,2,'Set up runner','success',16.0);
INSERT INTO "job_steps" VALUES(144704878842,3,'Node Cleanup','success',0.0);
INSERT INTO "job_steps" VALUES(144704878842,4,'Check out code','success',3.0);
INSERT INTO "job_steps" VALUES(144704878842,5,'Check out CI tooling','success',2.0);
INSERT INTO "job_steps" VALUES(144704878842,6,'Setup Python','success',9.0);
INSERT INTO "job_steps" VALUES(144704878842,7,'Retry Setup Python','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704878842,8,'Download k8s-snap','success',17.0);
INSERT INTO "job_steps" VALUES(144704878842,9,'Setup LXD','success',22.0);
INSERT INTO "job_steps" VALUES(144704878842,10,'Cleanup LXD after failure','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704878842,11,'Retry Setup LXD','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704878842,12,'Setup Multipass','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704878842,13,'Install tox','success',19.0);
INSERT INTO "job_steps" VALUES(144704878842,14,'Generate names for step and artifacts','success',0.0);
INSERT INTO "job_steps" VALUES(144704878842,15,'Collect run context','success',0.0);
INSERT INTO "job_steps" VALUES(144704878842,16,'Run test_version_downgrades_with_rollback','failure',1671.0);
INSERT INTO "job_steps" VALUES(144704878842,17,'Report failure context','success',0.0);
INSERT INTO "job_steps" VALUES(144704878842,18,'Prepare inspection reports','success',0.0);
INSERT INTO "job_steps" VALUES(144704878842,19,'Upload inspection report artifact','success',3.0);
INSERT INTO "job_steps" VALUES(144704878842,20,'Upload CNCF conformance report artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704878842,21,'Generate HTML test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704878842,22,'Upload html test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704878842,23,'Upload test metadata','success',0.0);
INSERT INTO "job_steps" VALUES(144704878842,24,'Upload result artifact','success',3.0);
INSERT INTO "job_steps" VALUES(144704878842,25,'Retry upload result artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704878842,48,'Post Setup Python','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704878842,49,'Post Check out CI tooling','success',0.0);
INSERT INTO "job_steps" VALUES(144704878842,50,'Post Check out code','success',1.0);
INSERT INTO "job_steps" VALUES(144704878842,51,'Complete job','success',0.0);
INSERT INTO "job_steps" VALUES(144704883895,1,'Set up job','success',5.0);
INSERT INTO "job_steps" VALUES(144704883895,2,'Set up runner','success',16.0);
INSERT INTO "job_steps" VALUES(144704883895,3,'Node Cleanup','success',1.0);
INSERT INTO "job_steps" VALUES(144704883895,4,'Check out code','success',5.0);
INSERT INTO "job_steps" VALUES(144704883895,5,'Check out CI tooling','success',3.0);
INSERT INTO "job_steps" VALUES(144704883895,6,'Setup Python','success',77.0);
INSERT INTO "job_steps" VALUES(144704883895,7,'Retry Setup Python','failure',31.0);
INSERT INTO "job_steps" VALUES(144704883895,8,'Download k8s-snap','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704883895,9,'Setup LXD','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704883895,10,'Cleanup LXD after failure','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704883895,11,'Retry Setup LXD','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704883895,12,'Setup Multipass','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704883895,13,'Install tox','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704883895,14,'Generate names for step and artifacts','success',0.0);
INSERT INTO "job_steps" VALUES(144704883895,15,'Collect run context','success',0.0);
INSERT INTO "job_steps" VALUES(144704883895,16,'Run test_version_downgrades_with_rollback','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704883895,17,'Report failure context','success',0.0);
INSERT INTO "job_steps" VALUES(144704883895,18,'Prepare inspection reports','success',0.0);
INSERT INTO "job_steps" VALUES(144704883895,19,'Upload inspection report artifact','success',2.0);
INSERT INTO "job_steps" VALUES(144704883895,20,'Upload CNCF conformance report artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704883895,21,'Generate HTML test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704883895,22,'Upload html test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704883895,23,'Upload test metadata','success',0.0);
INSERT INTO "job_steps" VALUES(144704883895,24,'Upload result artifact','success',3.0);
INSERT INTO "job_steps" VALUES(144704883895,25,'Retry upload result artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704883895,47,'Post Retry Setup Python','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704883895,48,'Post Setup Python','skipped',0.0);
INSERT INTO "job_steps" VALUES(144704883895,49,'Post Check out CI tooling','success',0.0);
INSERT INTO "job_steps" VALUES(144704883895,50,'Post Check out code','success',1.0);
INSERT INTO "job_steps" VALUES(144704883895,51,'Complete job','success',0.0);
INSERT INTO "job_steps" VALUES(143890991904,1,'Set up job','success',4.0);
INSERT INTO "job_steps" VALUES(143890991904,2,'Set up runner','success',24.0);
INSERT INTO "job_steps" VALUES(143890991904,3,'Node Cleanup','success',0.0);
INSERT INTO "job_steps" VALUES(143890991904,4,'Check out code','success',82.0);
INSERT INTO "job_steps" VALUES(143890991904,5,'Check out CI tooling','success',1.0);
INSERT INTO "job_steps" VALUES(143890991904,6,'Setup Python','success',29.0);
INSERT INTO "job_steps" VALUES(143890991904,7,'Download k8s-snap','success',31.0);
INSERT INTO "job_steps" VALUES(143890991904,8,'Setup LXD','success',25.0);
INSERT INTO "job_steps" VALUES(143890991904,9,'Cleanup LXD after failure','skipped',0.0);
INSERT INTO "job_steps" VALUES(143890991904,10,'Retry Setup LXD','skipped',0.0);
INSERT INTO "job_steps" VALUES(143890991904,11,'Setup Multipass','skipped',0.0);
INSERT INTO "job_steps" VALUES(143890991904,12,'Install tox','success',21.0);
INSERT INTO "job_steps" VALUES(143890991904,13,'Generate names for step and artifacts','success',0.0);
INSERT INTO "job_steps" VALUES(143890991904,14,'Collect run context','success',0.0);
INSERT INTO "job_steps" VALUES(143890991904,15,'Run test_version_upgrades','failure',1368.0);
INSERT INTO "job_steps" VALUES(143890991904,16,'Report failure context','success',0.0);
INSERT INTO "job_steps" VALUES(143890991904,17,'Prepare inspection reports','success',0.0);
INSERT INTO "job_steps" VALUES(143890991904,18,'Upload inspection report artifact','success',3.0);
INSERT INTO "job_steps" VALUES(143890991904,19,'Upload CNCF conformance report artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(143890991904,20,'Generate HTML test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(143890991904,21,'Upload html test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(143890991904,22,'Upload test metadata','success',0.0);
INSERT INTO "job_steps" VALUES(143890991904,23,'Run actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9','success',6.0);
INSERT INTO "job_steps" VALUES(143890991904,44,'Post Setup Python','skipped',0.0);
INSERT INTO "job_steps" VALUES(143890991904,45,'Post Check out CI tooling','success',0.0);
INSERT INTO "job_steps" VALUES(143890991904,46,'Post Check out code','success',1.0);
INSERT INTO "job_steps" VALUES(143890991904,47,'Complete job','success',0.0);
INSERT INTO "job_steps" VALUES(143891206240,1,'Set up job','success',20.0);
INSERT INTO "job_steps" VALUES(143891206240,2,'Set up runner','success',51.0);
INSERT INTO "job_steps" VALUES(143891206240,3,'Node Cleanup','success',0.0);
INSERT INTO "job_steps" VALUES(143891206240,4,'Check out code','success',8.0);
INSERT INTO "job_steps" VALUES(143891206240,5,'Check out CI tooling','success',2.0);
INSERT INTO "job_steps" VALUES(143891206240,6,'Setup Python','failure',33.0);
INSERT INTO "job_steps" VALUES(143891206240,7,'Download k8s-snap','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891206240,8,'Setup LXD','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891206240,9,'Cleanup LXD after failure','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891206240,10,'Retry Setup LXD','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891206240,11,'Setup Multipass','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891206240,12,'Install tox','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891206240,13,'Generate names for step and artifacts','success',0.0);
INSERT INTO "job_steps" VALUES(143891206240,14,'Collect run context','success',0.0);
INSERT INTO "job_steps" VALUES(143891206240,15,'Run test_version_downgrades_with_rollback','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891206240,16,'Report failure context','success',0.0);
INSERT INTO "job_steps" VALUES(143891206240,17,'Prepare inspection reports','success',0.0);
INSERT INTO "job_steps" VALUES(143891206240,18,'Upload inspection report artifact','success',29.0);
INSERT INTO "job_steps" VALUES(143891206240,19,'Upload CNCF conformance report artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891206240,20,'Generate HTML test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891206240,21,'Upload html test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891206240,22,'Upload test metadata','success',0.0);
INSERT INTO "job_steps" VALUES(143891206240,23,'Run actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9','success',2.0);
INSERT INTO "job_steps" VALUES(143891206240,44,'Post Setup Python','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891206240,45,'Post Check out CI tooling','success',1.0);
INSERT INTO "job_steps" VALUES(143891206240,46,'Post Check out code','success',0.0);
INSERT INTO "job_steps" VALUES(143891206240,47,'Complete job','success',0.0);
INSERT INTO "job_steps" VALUES(143891232714,1,'Set up job','success',30.0);
INSERT INTO "job_steps" VALUES(143891232714,2,'Set up runner','success',45.0);
INSERT INTO "job_steps" VALUES(143891232714,3,'Node Cleanup','success',0.0);
INSERT INTO "job_steps" VALUES(143891232714,4,'Check out code','success',16.0);
INSERT INTO "job_steps" VALUES(143891232714,5,'Check out CI tooling','success',2.0);
INSERT INTO "job_steps" VALUES(143891232714,6,'Setup Python','success',37.0);
INSERT INTO "job_steps" VALUES(143891232714,7,'Download k8s-snap','success',23.0);
INSERT INTO "job_steps" VALUES(143891232714,8,'Setup LXD','success',43.0);
INSERT INTO "job_steps" VALUES(143891232714,9,'Cleanup LXD after failure','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891232714,10,'Retry Setup LXD','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891232714,11,'Setup Multipass','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891232714,12,'Install tox','success',78.0);
INSERT INTO "job_steps" VALUES(143891232714,13,'Generate names for step and artifacts','success',0.0);
INSERT INTO "job_steps" VALUES(143891232714,14,'Collect run context','success',0.0);
INSERT INTO "job_steps" VALUES(143891232714,15,'Run test_version_upgrades','success',1805.0);
INSERT INTO "job_steps" VALUES(143891232714,16,'Report failure context','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891232714,17,'Prepare inspection reports','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891232714,18,'Upload inspection report artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891232714,19,'Upload CNCF conformance report artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891232714,20,'Generate HTML test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891232714,21,'Upload html test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891232714,22,'Upload test metadata','success',0.0);
INSERT INTO "job_steps" VALUES(143891232714,23,'Run actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9','failure',136.0);
INSERT INTO "job_steps" VALUES(143891232714,44,'Post Setup Python','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891232714,45,'Post Check out CI tooling','success',1.0);
INSERT INTO "job_steps" VALUES(143891232714,46,'Post Check out code','success',0.0);
INSERT INTO "job_steps" VALUES(143891232714,47,'Complete job','success',1.0);
INSERT INTO "job_steps" VALUES(143891334295,1,'Set up job','success',2.0);
INSERT INTO "job_steps" VALUES(143891334295,2,'Node Cleanup','success',56.0);
INSERT INTO "job_steps" VALUES(143891334295,3,'Check out code','success',3.0);
INSERT INTO "job_steps" VALUES(143891334295,4,'Check out CI tooling','success',1.0);
INSERT INTO "job_steps" VALUES(143891334295,5,'Setup Python','success',0.0);
INSERT INTO "job_steps" VALUES(143891334295,6,'Download k8s-snap','success',8.0);
INSERT INTO "job_steps" VALUES(143891334295,7,'Setup LXD','success',38.0);
INSERT INTO "job_steps" VALUES(143891334295,8,'Cleanup LXD after failure','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891334295,9,'Retry Setup LXD','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891334295,10,'Setup Multipass','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891334295,11,'Install tox','success',13.0);
INSERT INTO "job_steps" VALUES(143891334295,12,'Generate names for step and artifacts','success',0.0);
INSERT INTO "job_steps" VALUES(143891334295,13,'Collect run context','success',0.0);
INSERT INTO "job_steps" VALUES(143891334295,14,'Run test_airgapped_with_image_mirror','failure',912.0);
INSERT INTO "job_steps" VALUES(143891334295,15,'Report failure context','success',0.0);
INSERT INTO "job_steps" VALUES(143891334295,16,'Prepare inspection reports','success',0.0);
INSERT INTO "job_steps" VALUES(143891334295,17,'Upload inspection report artifact','success',2.0);
INSERT INTO "job_steps" VALUES(143891334295,18,'Upload CNCF conformance report artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891334295,19,'Generate HTML test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891334295,20,'Upload html test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891334295,21,'Upload test metadata','success',1.0);
INSERT INTO "job_steps" VALUES(143891334295,22,'Run actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9','success',2.0);
INSERT INTO "job_steps" VALUES(143891334295,42,'Post Setup Python','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891334295,43,'Post Check out CI tooling','success',0.0);
INSERT INTO "job_steps" VALUES(143891334295,44,'Post Check out code','success',0.0);
INSERT INTO "job_steps" VALUES(143891334295,45,'Complete job','success',0.0);
INSERT INTO "job_steps" VALUES(143891350403,1,'Set up job','success',2.0);
INSERT INTO "job_steps" VALUES(143891350403,2,'Node Cleanup','success',78.0);
INSERT INTO "job_steps" VALUES(143891350403,3,'Check out code','success',2.0);
INSERT INTO "job_steps" VALUES(143891350403,4,'Check out CI tooling','success',0.0);
INSERT INTO "job_steps" VALUES(143891350403,5,'Setup Python','success',1.0);
INSERT INTO "job_steps" VALUES(143891350403,6,'Download k8s-snap','success',4.0);
INSERT INTO "job_steps" VALUES(143891350403,7,'Setup LXD','success',34.0);
INSERT INTO "job_steps" VALUES(143891350403,8,'Cleanup LXD after failure','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891350403,9,'Retry Setup LXD','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891350403,10,'Setup Multipass','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891350403,11,'Install tox','success',353.0);
INSERT INTO "job_steps" VALUES(143891350403,12,'Generate names for step and artifacts','success',0.0);
INSERT INTO "job_steps" VALUES(143891350403,13,'Collect run context','success',0.0);
INSERT INTO "job_steps" VALUES(143891350403,14,'Run test_feature_controller','failure',3568.0);
INSERT INTO "job_steps" VALUES(143891350403,15,'Report failure context','success',0.0);
INSERT INTO "job_steps" VALUES(143891350403,16,'Prepare inspection reports','success',0.0);
INSERT INTO "job_steps" VALUES(143891350403,17,'Upload inspection report artifact','success',2.0);
INSERT INTO "job_steps" VALUES(143891350403,18,'Upload CNCF conformance report artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891350403,19,'Generate HTML test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891350403,20,'Upload html test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891350403,21,'Upload test metadata','success',0.0);
INSERT INTO "job_steps" VALUES(143891350403,22,'Run actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9','success',2.0);
INSERT INTO "job_steps" VALUES(143891350403,42,'Post Setup Python','skipped',0.0);
INSERT INTO "job_steps" VALUES(143891350403,43,'Post Check out CI tooling','success',0.0);
INSERT INTO "job_steps" VALUES(143891350403,44,'Post Check out code','success',0.0);
INSERT INTO "job_steps" VALUES(143891350403,45,'Complete job','success',0.0);
INSERT INTO "job_steps" VALUES(143099951755,1,'Set up job','success',5.0);
INSERT INTO "job_steps" VALUES(143099951755,2,'Set up runner','success',67.0);
INSERT INTO "job_steps" VALUES(143099951755,3,'Node Cleanup','success',0.0);
INSERT INTO "job_steps" VALUES(143099951755,4,'Check out code','success',19.0);
INSERT INTO "job_steps" VALUES(143099951755,5,'Check out CI tooling','success',23.0);
INSERT INTO "job_steps" VALUES(143099951755,6,'Setup Python','success',49.0);
INSERT INTO "job_steps" VALUES(143099951755,7,'Download k8s-snap','success',36.0);
INSERT INTO "job_steps" VALUES(143099951755,8,'Setup LXD','success',36.0);
INSERT INTO "job_steps" VALUES(143099951755,9,'Cleanup LXD after failure','skipped',0.0);
INSERT INTO "job_steps" VALUES(143099951755,10,'Retry Setup LXD','skipped',0.0);
INSERT INTO "job_steps" VALUES(143099951755,11,'Setup Multipass','skipped',0.0);
INSERT INTO "job_steps" VALUES(143099951755,12,'Install tox','success',10.0);
INSERT INTO "job_steps" VALUES(143099951755,13,'Generate names for step and artifacts','success',0.0);
INSERT INTO "job_steps" VALUES(143099951755,14,'Collect run context','success',0.0);
INSERT INTO "job_steps" VALUES(143099951755,15,'Run test_version_downgrades_with_rollback','failure',3694.0);
INSERT INTO "job_steps" VALUES(143099951755,16,'Report failure context','success',0.0);
INSERT INTO "job_steps" VALUES(143099951755,17,'Prepare inspection reports','success',0.0);
INSERT INTO "job_steps" VALUES(143099951755,18,'Upload inspection report artifact','success',4.0);
INSERT INTO "job_steps" VALUES(143099951755,19,'Upload CNCF conformance report artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(143099951755,20,'Generate HTML test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(143099951755,21,'Upload html test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(143099951755,22,'Upload test metadata','success',0.0);
INSERT INTO "job_steps" VALUES(143099951755,23,'Run actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9','success',2.0);
INSERT INTO "job_steps" VALUES(143099951755,44,'Post Setup Python','skipped',0.0);
INSERT INTO "job_steps" VALUES(143099951755,45,'Post Check out CI tooling','success',0.0);
INSERT INTO "job_steps" VALUES(143099951755,46,'Post Check out code','success',0.0);
INSERT INTO "job_steps" VALUES(143099951755,47,'Complete job','success',1.0);
INSERT INTO "job_steps" VALUES(143099977243,1,'Set up job','success',6.0);
INSERT INTO "job_steps" VALUES(143099977243,2,'Set up runner','success',15.0);
INSERT INTO "job_steps" VALUES(143099977243,3,'Node Cleanup','success',1.0);
INSERT INTO "job_steps" VALUES(143099977243,4,'Check out code','success',4.0);
INSERT INTO "job_steps" VALUES(143099977243,5,'Check out CI tooling','success',2.0);
INSERT INTO "job_steps" VALUES(143099977243,6,'Setup Python','success',9.0);
INSERT INTO "job_steps" VALUES(143099977243,7,'Download k8s-snap','success',14.0);
INSERT INTO "job_steps" VALUES(143099977243,8,'Setup LXD','success',25.0);
INSERT INTO "job_steps" VALUES(143099977243,9,'Cleanup LXD after failure','skipped',0.0);
INSERT INTO "job_steps" VALUES(143099977243,10,'Retry Setup LXD','skipped',0.0);
INSERT INTO "job_steps" VALUES(143099977243,11,'Setup Multipass','skipped',0.0);
INSERT INTO "job_steps" VALUES(143099977243,12,'Install tox','success',14.0);
INSERT INTO "job_steps" VALUES(143099977243,13,'Generate names for step and artifacts','success',0.0);
INSERT INTO "job_steps" VALUES(143099977243,14,'Collect run context','success',0.0);
INSERT INTO "job_steps" VALUES(143099977243,15,'Run test_version_downgrades_with_rollback','failure',3054.0);
INSERT INTO "job_steps" VALUES(143099977243,16,'Report failure context','success',0.0);
INSERT INTO "job_steps" VALUES(143099977243,17,'Prepare inspection reports','success',0.0);
INSERT INTO "job_steps" VALUES(143099977243,18,'Upload inspection report artifact','success',5.0);
INSERT INTO "job_steps" VALUES(143099977243,19,'Upload CNCF conformance report artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(143099977243,20,'Generate HTML test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(143099977243,21,'Upload html test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(143099977243,22,'Upload test metadata','success',0.0);
INSERT INTO "job_steps" VALUES(143099977243,23,'Run actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9','success',3.0);
INSERT INTO "job_steps" VALUES(143099977243,44,'Post Setup Python','skipped',0.0);
INSERT INTO "job_steps" VALUES(143099977243,45,'Post Check out CI tooling','success',2.0);
INSERT INTO "job_steps" VALUES(143099977243,46,'Post Check out code','success',0.0);
INSERT INTO "job_steps" VALUES(143099977243,47,'Complete job','success',1.0);
INSERT INTO "job_steps" VALUES(143099983832,1,'Set up job','success',4.0);
INSERT INTO "job_steps" VALUES(143099983832,2,'Set up runner','success',17.0);
INSERT INTO "job_steps" VALUES(143099983832,3,'Node Cleanup','success',0.0);
INSERT INTO "job_steps" VALUES(143099983832,4,'Check out code','success',3.0);
INSERT INTO "job_steps" VALUES(143099983832,5,'Check out CI tooling','success',2.0);
INSERT INTO "job_steps" VALUES(143099983832,6,'Setup Python','success',13.0);
INSERT INTO "job_steps" VALUES(143099983832,7,'Download k8s-snap','success',6.0);
INSERT INTO "job_steps" VALUES(143099983832,8,'Setup LXD','success',24.0);
INSERT INTO "job_steps" VALUES(143099983832,9,'Cleanup LXD after failure','skipped',0.0);
INSERT INTO "job_steps" VALUES(143099983832,10,'Retry Setup LXD','skipped',0.0);
INSERT INTO "job_steps" VALUES(143099983832,11,'Setup Multipass','skipped',0.0);
INSERT INTO "job_steps" VALUES(143099983832,12,'Install tox','success',39.0);
INSERT INTO "job_steps" VALUES(143099983832,13,'Generate names for step and artifacts','success',0.0);
INSERT INTO "job_steps" VALUES(143099983832,14,'Collect run context','success',0.0);
INSERT INTO "job_steps" VALUES(143099983832,15,'Run test_version_downgrades_with_rollback','failure',2549.0);
INSERT INTO "job_steps" VALUES(143099983832,16,'Report failure context','success',1.0);
INSERT INTO "job_steps" VALUES(143099983832,17,'Prepare inspection reports','success',0.0);
INSERT INTO "job_steps" VALUES(143099983832,18,'Upload inspection report artifact','success',3.0);
INSERT INTO "job_steps" VALUES(143099983832,19,'Upload CNCF conformance report artifact','skipped',0.0);
INSERT INTO "job_steps" VALUES(143099983832,20,'Generate HTML test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(143099983832,21,'Upload html test report','skipped',0.0);
INSERT INTO "job_steps" VALUES(143099983832,22,'Upload test metadata','success',0.0);
INSERT INTO "job_steps" VALUES(143099983832,23,'Run actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9','success',2.0);
INSERT INTO "job_steps" VALUES(143099983832,44,'Post Setup Python','skipped',0.0);
INSERT INTO "job_steps" VALUES(143099983832,45,'Post Check out CI tooling','success',1.0);
INSERT INTO "job_steps" VALUES(143099983832,46,'Post Check out code','success',0.0);
INSERT INTO "job_steps" VALUES(143099983832,47,'Complete job','success',1.0);
CREATE TABLE jobs (
    job_id  INTEGER PRIMARY KEY,
    run_id  INTEGER NOT NULL, attempt INTEGER NOT NULL,
    config_id INTEGER NOT NULL REFERENCES configs,
    test_id   INTEGER NOT NULL DEFAULT 0 REFERENCES tests,
    runner_id INTEGER REFERENCES runners,
    job_name TEXT NOT NULL, caller_job TEXT, html_url TEXT NOT NULL,
    started_at TEXT, completed_at TEXT, duration_s REAL,

    failed_step_name   TEXT,
    failed_step_number INTEGER,
    log_available      INTEGER,

    tested_revision TEXT NOT NULL DEFAULT '',
    tested_artifact TEXT NOT NULL DEFAULT '',
    collection_ref  TEXT NOT NULL DEFAULT '',
    collection_sha  TEXT NOT NULL DEFAULT '',

    signature_id   TEXT REFERENCES signatures,
    router_rule_id TEXT REFERENCES router_rules,
    FOREIGN KEY (run_id, attempt) REFERENCES runs ON DELETE CASCADE,
    CHECK (signature_id IS NULL OR router_rule_id IS NULL),
    CHECK (tested_revision = '' OR tested_artifact = '')
);
INSERT INTO "jobs" VALUES(115063179902,38325492624,1,3106246734259514331,1287304177846722168,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.35-classic/edge) / tests/test_annotations.py::test_skip_services_stop_on_remove','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063179902','2026-10-13T00:05:49Z','2026-10-13T00:12:08Z',379.0,'Setup LXD',7,NULL,'','','','',NULL,'infra.provisioning.lxd');
INSERT INTO "jobs" VALUES(115063196868,38325492624,1,3585026357146120001,1502040164224341507,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063196868','2026-10-13T01:13:56Z','2026-10-13T01:51:21Z',2245.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(115063196956,38325492624,1,3585026357146120001,5278883307534541841,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063196956','2026-10-13T01:46:54Z','2026-10-13T02:06:44Z',1190.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(115063197866,38325492624,1,1091233360163381197,7313142146399926102,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.33-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063197866','2026-10-13T01:00:15Z','2026-10-13T02:03:49Z',3814.0,'Run test_version_downgrades_with_rollback',14,1,'','','','','7c4a0bbf6eec3050',NULL);
INSERT INTO "jobs" VALUES(115063209899,38325492624,1,8644005367960536592,5505640958385022528,4097868688512300027,'Integration (ubuntu:24.04, amd64, latest/edge) / tests/test_clustering.py::test_join_with_custom_token_name','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063209899','2026-10-13T00:34:49Z','2026-10-13T02:05:50Z',5461.0,'Run test_join_with_custom_token_name',13,1,'','','','','cbb87f101d781266',NULL);
INSERT INTO "jobs" VALUES(115063217220,38325492624,1,8644005367960536592,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063217220','2026-10-13T01:29:08Z','2026-10-13T02:11:02Z',2514.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(115063217236,38325492624,1,8644005367960536592,5278883307534541841,4097868688512300027,'Integration (ubuntu:24.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063217236','2026-10-13T01:53:40Z','2026-10-13T02:09:20Z',940.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(115063217543,38325492624,1,1847388962245827946,7313142146399926102,4665677964644239986,'Integration (ubuntu:22.04, arm64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063217543','2026-10-13T01:54:33Z','2026-10-13T02:44:31Z',2998.0,'Run test_version_downgrades_with_rollback',14,1,'','','','','462cdded92e7dfaf',NULL);
INSERT INTO "jobs" VALUES(115063228415,38325492624,1,7548057081016589128,7313142146399926102,4665677964644239986,'Integration (ubuntu:22.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063228415','2026-10-13T01:56:06Z','2026-10-13T02:44:51Z',2925.0,'Run test_version_downgrades_with_rollback',14,1,'','','','','40a71c1cc7cfb11b',NULL);
INSERT INTO "jobs" VALUES(115063228435,38325492624,1,7548057081016589128,1502040164224341507,4665677964644239986,'Integration (ubuntu:22.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063228435','2026-10-13T01:55:19Z','2026-10-13T02:33:05Z',2266.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(115063228575,38325492624,1,7548057081016589128,5278883307534541841,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063228575','2026-10-13T01:57:11Z','2026-10-13T02:16:04Z',1133.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(115063228838,38325492624,1,1400677618049810108,1502040164224341507,4665677964644239986,'Integration (ubuntu:22.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063228838','2026-10-13T01:12:40Z','2026-10-13T01:58:34Z',2754.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(115063228965,38325492624,1,1400677618049810108,5278883307534541841,5095741496078584704,'Integration (ubuntu:22.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063228965','2026-10-13T01:29:05Z','2026-10-13T01:41:03Z',718.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(115063229222,38325492624,1,252907129527873164,1502040164224341507,8966257805102741743,'Integration (ubuntu:26.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063229222','2026-10-13T01:15:16Z','2026-10-13T01:58:17Z',2581.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(115063229608,38325492624,1,252907129527873164,5278883307534541841,4097868688512300027,'Integration (ubuntu:26.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063229608','2026-10-13T01:48:53Z','2026-10-13T02:04:12Z',919.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(115063230645,38325492624,1,7988720352579174466,1502040164224341507,4665677964644239986,'Integration (ubuntu:24.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063230645','2026-10-13T01:05:28Z','2026-10-13T01:49:54Z',2666.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(115063231209,38325492624,1,7988720352579174466,5278883307534541841,5095741496078584704,'Integration (ubuntu:24.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063231209','2026-10-13T01:05:47Z','2026-10-13T01:15:51Z',604.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(115063240930,38325492624,1,9022218679442163638,7313142146399926102,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.34-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063240930','2026-10-13T01:47:00Z','2026-10-13T01:58:49Z',709.0,'Run test_version_downgrades_with_rollback',14,1,'','','','','e0ac6b603e274f49',NULL);
INSERT INTO "jobs" VALUES(115063241749,38325492624,1,7941391798915017893,7313142146399926102,4665677964644239986,'Integration (ubuntu:22.04, arm64, 1.34-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063241749','2026-10-13T01:48:39Z','2026-10-13T02:44:42Z',3363.0,'Run test_version_downgrades_with_rollback',14,1,'','','','','40a71c1cc7cfb11b',NULL);
INSERT INTO "jobs" VALUES(115063242842,38325492624,1,57491155393445239,1502040164224341507,4665677964644239986,'Integration (ubuntu:26.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063242842','2026-10-13T01:07:43Z','2026-10-13T01:47:28Z',2385.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(115063243500,38325492624,1,57491155393445239,5278883307534541841,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063243500','2026-10-13T01:08:24Z','2026-10-13T01:19:23Z',659.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(115063243975,38325492624,1,7842329448642706937,1502040164224341507,4665677964644239986,'Integration (ubuntu:26.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063243975','2026-10-13T01:08:16Z','2026-10-13T01:53:02Z',2686.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(115063244381,38325492624,1,7842329448642706937,5278883307534541841,5095741496078584704,'Integration (ubuntu:26.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063244381','2026-10-13T01:13:14Z','2026-10-13T01:24:47Z',693.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(115063247952,38325492624,1,8021238233161230949,1502040164224341507,4665677964644239986,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063247952','2026-10-13T02:00:27Z','2026-10-13T02:45:25Z',2698.0,'Run test_version_upgrades',14,1,'','','','','a9849d4684ceb073',NULL);
INSERT INTO "jobs" VALUES(115063248159,38325492624,1,8021238233161230949,7313142146399926102,4665677964644239986,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063248159','2026-10-13T02:00:50Z','2026-10-13T02:45:21Z',2671.0,'Run test_version_downgrades_with_rollback',14,1,'','','','','baa0ed1c73cbdc79',NULL);
INSERT INTO "jobs" VALUES(115063249506,38325492624,1,5008331583213847611,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063249506','2026-10-13T02:16:33Z','2026-10-13T03:10:00Z',3207.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(115063250043,38325492624,1,5008331583213847611,5278883307534541841,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063250043','2026-10-13T02:26:56Z','2026-10-13T02:48:58Z',1322.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(115063250347,38325492624,1,5980816056462601041,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063250347','2026-10-13T02:10:51Z','2026-10-13T02:47:22Z',2191.0,'Run test_version_upgrades',14,1,'','','','','238e8243f76ddc60',NULL);
INSERT INTO "jobs" VALUES(115063250354,38325492624,1,5980816056462601041,5278883307534541841,4097868688512300027,'Integration (ubuntu:22.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063250354','2026-10-13T02:25:33Z','2026-10-13T02:44:23Z',1130.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(115063252532,38325492624,1,4861522181507758756,1502040164224341507,4665677964644239986,'Integration (ubuntu:24.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063252532','2026-10-13T01:08:48Z','2026-10-13T01:44:27Z',2139.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(115063252772,38325492624,1,4861522181507758756,5278883307534541841,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063252772','2026-10-13T01:13:27Z','2026-10-13T01:25:41Z',734.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(115063256925,38325492624,1,928970396406329016,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063256925','2026-10-13T01:35:22Z','2026-10-13T02:06:54Z',1892.0,'Run test_version_upgrades',14,1,'','','','','7296136bc38d37ff',NULL);
INSERT INTO "jobs" VALUES(115063257131,38325492624,1,928970396406329016,5278883307534541841,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38325492624/job/115063257131','2026-10-13T01:54:56Z','2026-10-13T02:09:41Z',885.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(115606486593,38488046943,1,4297562881687072844,6241472316856987584,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_containerd.py::test_containerd','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606486593','2026-10-14T00:42:01Z','2026-10-14T00:48:32Z',391.0,'Run test_containerd',13,1,'','','','','2968f86e61478acc',NULL);
INSERT INTO "jobs" VALUES(115606493269,38488046943,1,4297562881687072844,1502040164224341507,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606493269','2026-10-14T03:43:11Z','2026-10-14T03:44:52Z',101.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(115606519544,38488046943,1,8929005144597117276,1794786915324169134,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.35-classic/edge) / tests/test_gateway.py::test_gateway','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606519544','2026-10-14T00:52:50Z','2026-10-14T01:01:18Z',508.0,'Run test_gateway',13,1,'','','','','d722795db15ed246',NULL);
INSERT INTO "jobs" VALUES(115606524170,38488046943,1,7030317622236259600,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.34-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606524170','2026-10-14T01:13:04Z','2026-10-14T01:51:51Z',2327.0,'Run test_version_upgrades',14,1,'','','','','7296136bc38d37ff',NULL);
INSERT INTO "jobs" VALUES(115606524302,38488046943,1,8929005144597117276,7313142146399926102,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606524302','2026-10-14T03:42:50Z','2026-10-14T03:44:41Z',111.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(115606526714,38488046943,1,1939769318328537906,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606526714','2026-10-14T03:43:23Z','2026-10-14T03:45:15Z',112.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(115606528400,38488046943,1,7011107965064077919,7313142146399926102,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606528400','2026-10-14T03:59:26Z','2026-10-14T04:01:10Z',104.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(115606528584,38488046943,1,7011107965064077919,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606528584','2026-10-14T03:58:35Z','2026-10-14T04:00:11Z',96.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(115606530652,38488046943,1,3585026357146120001,1502040164224341507,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606530652','2026-10-14T03:41:56Z','2026-10-14T04:20:31Z',2315.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(115606531076,38488046943,1,3585026357146120001,5278883307534541841,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606531076','2026-10-14T02:00:23Z','2026-10-14T02:15:34Z',911.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(115606539153,38488046943,1,9022218679442163638,7313142146399926102,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.34-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606539153','2026-10-14T03:42:55Z','2026-10-14T03:44:51Z',116.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(115606540841,38488046943,1,8422849808202953681,6826525042822379381,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.35-classic/edge) / tests/test_clustering.py::test_concurrent_membership_restart_operations','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606540841','2026-10-14T00:19:09Z','2026-10-14T00:42:51Z',1422.0,'Run test_concurrent_membership_restart_operations',13,1,'','','','','e444e8bbba287346',NULL);
INSERT INTO "jobs" VALUES(115606542466,38488046943,1,57491155393445239,5278883307534541841,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606542466','2026-10-14T01:44:53Z','2026-10-14T01:55:57Z',664.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(115606542512,38488046943,1,57491155393445239,1502040164224341507,4665677964644239986,'Integration (ubuntu:26.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606542512','2026-10-14T01:15:14Z','2026-10-14T01:49:38Z',2064.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(115606549573,38488046943,1,8422849808202953681,7313142146399926102,4665677964644239986,'Integration (ubuntu:26.04, arm64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606549573','2026-10-14T01:15:14Z','2026-10-14T01:55:06Z',2392.0,'Run test_version_downgrades_with_rollback',14,1,'','','','','7d6a50cfd6936b87',NULL);
INSERT INTO "jobs" VALUES(115606555756,38488046943,1,4861522181507758756,5278883307534541841,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606555756','2026-10-14T01:40:25Z','2026-10-14T01:51:07Z',642.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(115606555763,38488046943,1,4861522181507758756,1502040164224341507,4665677964644239986,'Integration (ubuntu:24.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606555763','2026-10-14T01:17:09Z','2026-10-14T01:53:23Z',2174.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(115606561438,38488046943,1,6587359407658800065,7313142146399926102,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.33-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606561438','2026-10-14T03:02:39Z','2026-10-14T03:03:52Z',73.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(115606568340,38488046943,1,7988720352579174466,1502040164224341507,4665677964644239986,'Integration (ubuntu:24.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606568340','2026-10-14T01:21:41Z','2026-10-14T02:04:07Z',2546.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(115606568491,38488046943,1,7988720352579174466,5278883307534541841,5095741496078584704,'Integration (ubuntu:24.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606568491','2026-10-14T01:45:31Z','2026-10-14T01:58:13Z',762.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(115606587247,38488046943,1,7842329448642706937,1221268159672579857,5095741496078584704,'Integration (ubuntu:26.04, arm64, latest/edge) / tests/test_airgapped.py::test_airgapped_with_image_mirror','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606587247','2026-10-14T00:12:19Z','2026-10-14T00:14:16Z',117.0,'Run test_airgapped_with_image_mirror',13,1,'','','','','cfdad54817091717',NULL);
INSERT INTO "jobs" VALUES(115606587451,38488046943,1,7842329448642706937,1287304177846722168,5095741496078584704,'Integration (ubuntu:26.04, arm64, latest/edge) / tests/test_annotations.py::test_skip_services_stop_on_remove','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606587451','2026-10-14T00:12:37Z','2026-10-14T00:14:37Z',120.0,'Run test_skip_services_stop_on_remove',13,1,'','','','','cfdad54817091717',NULL);
INSERT INTO "jobs" VALUES(115606595549,38488046943,1,7591004629883704910,2422760538260937780,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.34-classic/edge) / tests/test_node_availability_zone.py::test_node_availability_zone[etcd-True]','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606595549','2026-10-14T01:13:24Z','2026-10-14T01:17:47Z',263.0,'Run test_node_availability_zone[etcd-True]',13,1,'','','','','cfdad54817091717',NULL);
INSERT INTO "jobs" VALUES(115606599190,38488046943,1,252907129527873164,1502040164224341507,8966257805102741743,'Integration (ubuntu:26.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606599190','2026-10-14T02:55:43Z','2026-10-14T03:42:00Z',2777.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(115606599205,38488046943,1,252907129527873164,5278883307534541841,4097868688512300027,'Integration (ubuntu:26.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606599205','2026-10-14T02:07:16Z','2026-10-14T02:22:25Z',909.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(115606599612,38488046943,1,252907129527873164,7313142146399926102,8966257805102741743,'Integration (ubuntu:26.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606599612','2026-10-14T03:47:07Z','2026-10-14T03:48:56Z',109.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(115606601245,38488046943,1,7842329448642706937,1502040164224341507,4665677964644239986,'Integration (ubuntu:26.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606601245','2026-10-14T01:23:06Z','2026-10-14T02:04:50Z',2504.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(115606601421,38488046943,1,7842329448642706937,5278883307534541841,5095741496078584704,'Integration (ubuntu:26.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606601421','2026-10-14T01:47:20Z','2026-10-14T01:58:18Z',658.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(115606612223,38488046943,1,7548057081016589128,1502040164224341507,4665677964644239986,'Integration (ubuntu:22.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606612223','2026-10-14T02:09:20Z','2026-10-14T02:46:48Z',2248.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(115606612265,38488046943,1,7548057081016589128,5278883307534541841,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606612265','2026-10-14T02:28:42Z','2026-10-14T02:46:44Z',1082.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(115606617904,38488046943,1,5008331583213847611,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606617904','2026-10-14T03:46:48Z','2026-10-14T03:48:27Z',99.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(115606617934,38488046943,1,5008331583213847611,7313142146399926102,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606617934','2026-10-14T03:59:35Z','2026-10-14T04:01:10Z',95.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(115606618029,38488046943,1,5008331583213847611,5278883307534541841,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606618029','2026-10-14T02:47:49Z','2026-10-14T03:10:37Z',1368.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(115606628443,38488046943,1,3106246734259514331,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606628443','2026-10-14T03:49:58Z','2026-10-14T03:51:40Z',102.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(115606629200,38488046943,1,3106246734259514331,7313142146399926102,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606629200','2026-10-14T03:56:39Z','2026-10-14T04:01:20Z',281.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(115606633185,38488046943,1,1400677618049810108,1502040164224341507,4665677964644239986,'Integration (ubuntu:22.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606633185','2026-10-14T01:52:48Z','2026-10-14T02:36:10Z',2602.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(115606633574,38488046943,1,1400677618049810108,5278883307534541841,5095741496078584704,'Integration (ubuntu:22.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606633574','2026-10-14T02:06:25Z','2026-10-14T02:20:06Z',821.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(115606657673,38488046943,1,5980816056462601041,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606657673','2026-10-14T03:57:43Z','2026-10-14T04:44:07Z',2784.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(115606657764,38488046943,1,5980816056462601041,7313142146399926102,8966257805102741743,'Integration (ubuntu:22.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606657764','2026-10-14T03:47:14Z','2026-10-14T03:49:14Z',120.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(115606658017,38488046943,1,5980816056462601041,5278883307534541841,4097868688512300027,'Integration (ubuntu:22.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606658017','2026-10-14T02:36:35Z','2026-10-14T02:58:56Z',1341.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(115606663916,38488046943,1,2520285257889381072,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606663916','2026-10-14T03:55:06Z','2026-10-14T03:57:16Z',130.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(115606664313,38488046943,1,2520285257889381072,7313142146399926102,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606664313','2026-10-14T03:58:07Z','2026-10-14T04:01:37Z',210.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(115606691294,38488046943,1,928970396406329016,4841900647150525261,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_ipv6_only','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606691294','2026-10-14T01:25:20Z','2026-10-14T01:29:23Z',243.0,'Setup LXD',7,NULL,'','','','',NULL,'infra.provisioning.lxd');
INSERT INTO "jobs" VALUES(115606695583,38488046943,1,928970396406329016,7313142146399926102,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606695583','2026-10-14T03:45:10Z','2026-10-14T03:47:24Z',134.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(115606695614,38488046943,1,928970396406329016,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606695614','2026-10-14T03:51:05Z','2026-10-14T03:53:01Z',116.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(115606695726,38488046943,1,928970396406329016,5278883307534541841,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606695726','2026-10-14T02:11:35Z','2026-10-14T02:28:07Z',992.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(115606704443,38488046943,1,8644005367960536592,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606704443','2026-10-14T03:55:19Z','2026-10-14T03:57:11Z',112.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(115606704626,38488046943,1,8644005367960536592,7313142146399926102,8966257805102741743,'Integration (ubuntu:24.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606704626','2026-10-14T03:55:14Z','2026-10-14T03:57:42Z',148.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(115606704637,38488046943,1,8644005367960536592,5278883307534541841,4097868688512300027,'Integration (ubuntu:24.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38488046943/job/115606704637','2026-10-14T02:11:41Z','2026-10-14T02:27:07Z',926.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116172422960,38657906287,1,59183182177401916,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.32-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172422960','2026-10-15T01:19:39Z','2026-10-15T01:21:02Z',83.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172428726,38657906287,1,8929005144597117276,1502040164224341507,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172428726','2026-10-15T01:45:30Z','2026-10-15T01:47:01Z',91.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172429019,38657906287,1,2629401735963515257,1502040164224341507,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.32-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172429019','2026-10-15T01:07:02Z','2026-10-15T01:08:35Z',93.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172436394,38657906287,1,3585026357146120001,1502040164224341507,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172436394','2026-10-15T01:50:23Z','2026-10-15T01:51:52Z',89.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172436635,38657906287,1,3585026357146120001,7313142146399926102,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172436635','2026-10-15T01:50:27Z','2026-10-15T01:51:59Z',92.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172436703,38657906287,1,3585026357146120001,5278883307534541841,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172436703','2026-10-15T02:14:10Z','2026-10-15T02:30:39Z',989.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116172491934,38657906287,1,9022218679442163638,7313142146399926102,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.34-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172491934','2026-10-15T01:54:36Z','2026-10-15T01:56:16Z',100.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172491939,38657906287,1,9022218679442163638,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.34-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172491939','2026-10-15T02:00:13Z','2026-10-15T02:01:41Z',88.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172498539,38657906287,1,928970396406329016,7068989555618619534,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / tests/test_clustering.py::test_concurrent_cp_membership_operations','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172498539','2026-10-15T00:33:03Z','2026-10-15T01:30:04Z',3421.0,NULL,NULL,0,'','','','',NULL,'infra.runner.lost');
INSERT INTO "jobs" VALUES(116172507965,38657906287,1,928970396406329016,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172507965','2026-10-15T02:08:50Z','2026-10-15T02:43:45Z',2095.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(116172508064,38657906287,1,928970396406329016,7313142146399926102,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172508064','2026-10-15T02:13:34Z','2026-10-15T02:14:52Z',78.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172508687,38657906287,1,928970396406329016,5278883307534541841,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172508687','2026-10-15T02:19:07Z','2026-10-15T02:34:27Z',920.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116172512657,38657906287,1,2229591086643684489,7313142146399926102,4665677964644239986,'Integration (ubuntu:22.04, arm64, 1.33-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172512657','2026-10-15T01:21:05Z','2026-10-15T02:17:32Z',3387.0,'Run test_version_downgrades_with_rollback',14,1,'','','','','e0ac6b603e274f49',NULL);
INSERT INTO "jobs" VALUES(116172527954,38657906287,1,5008331583213847611,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172527954','2026-10-15T03:43:14Z','2026-10-15T03:45:02Z',108.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172527957,38657906287,1,6587359407658800065,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.33-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172527957','2026-10-15T01:38:39Z','2026-10-15T01:40:19Z',100.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172528187,38657906287,1,5008331583213847611,7313142146399926102,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172528187','2026-10-15T03:44:18Z','2026-10-15T03:45:46Z',88.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172528206,38657906287,1,6587359407658800065,7313142146399926102,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.33-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172528206','2026-10-15T01:49:13Z','2026-10-15T01:50:43Z',90.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172528253,38657906287,1,5008331583213847611,5278883307534541841,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172528253','2026-10-15T02:33:12Z','2026-10-15T02:55:40Z',1348.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116172531112,38657906287,1,57491155393445239,2021453073612121776,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.37-classic/edge) / tests/test_config_propagation.py::test_config_propagation','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172531112','2026-10-15T00:49:54Z','2026-10-15T01:35:54Z',2760.0,NULL,NULL,0,'','','','',NULL,'infra.runner.lost');
INSERT INTO "jobs" VALUES(116172538016,38657906287,1,57491155393445239,5502629962786338651,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.37-classic/edge) / tests/test_user_config.py::test_user_config','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172538016','2026-10-15T02:01:11Z','2026-10-15T02:02:52Z',101.0,'Run test_user_config',13,1,'','','','','ce41aa9f5a1fbfa9',NULL);
INSERT INTO "jobs" VALUES(116172538280,38657906287,1,57491155393445239,1502040164224341507,4665677964644239986,'Integration (ubuntu:26.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172538280','2026-10-15T01:36:49Z','2026-10-15T02:11:27Z',2078.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(116172538298,38657906287,1,57491155393445239,5278883307534541841,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172538298','2026-10-15T02:10:18Z','2026-10-15T02:21:23Z',665.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116172550701,38657906287,1,8644005367960536592,5996455134349631606,4097868688512300027,'Integration (ubuntu:24.04, amd64, latest/edge) / tests/test_external_certificates.py::test_vault_certificates','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172550701','2026-10-15T01:05:49Z','2026-10-15T01:15:57Z',608.0,'Run test_vault_certificates',13,1,'','','','','31bad0ec48a537c6',NULL);
INSERT INTO "jobs" VALUES(116172557163,38657906287,1,8644005367960536592,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172557163','2026-10-15T02:00:49Z','2026-10-15T02:02:20Z',91.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172557182,38657906287,1,8644005367960536592,7313142146399926102,8966257805102741743,'Integration (ubuntu:24.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172557182','2026-10-15T02:05:38Z','2026-10-15T02:07:05Z',87.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172557411,38657906287,1,8644005367960536592,5278883307534541841,4097868688512300027,'Integration (ubuntu:24.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172557411','2026-10-15T02:18:36Z','2026-10-15T02:33:51Z',915.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116172562964,38657906287,1,4861522181507758756,1502040164224341507,4665677964644239986,'Integration (ubuntu:24.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172562964','2026-10-15T01:36:33Z','2026-10-15T02:10:54Z',2061.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(116172563083,38657906287,1,4861522181507758756,5278883307534541841,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172563083','2026-10-15T02:02:01Z','2026-10-15T02:14:50Z',769.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116172566477,38657906287,1,2520285257889381072,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172566477','2026-10-15T03:42:45Z','2026-10-15T03:44:26Z',101.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172569408,38657906287,1,1939769318328537906,5996455134349631606,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_external_certificates.py::test_vault_certificates','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172569408','2026-10-15T01:06:00Z','2026-10-15T01:18:37Z',757.0,'Run test_vault_certificates',13,1,'','','','','31bad0ec48a537c6',NULL);
INSERT INTO "jobs" VALUES(116172574457,38657906287,1,7030317622236259600,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.34-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172574457','2026-10-15T01:38:09Z','2026-10-15T01:39:41Z',92.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172575749,38657906287,1,1939769318328537906,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172575749','2026-10-15T02:23:51Z','2026-10-15T02:25:42Z',111.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172575942,38657906287,1,1939769318328537906,7313142146399926102,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172575942','2026-10-15T02:13:26Z','2026-10-15T02:15:04Z',98.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172587142,38657906287,1,7011107965064077919,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172587142','2026-10-15T03:55:34Z','2026-10-15T03:57:11Z',97.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172595015,38657906287,1,4297562881687072844,1502040164224341507,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172595015','2026-10-15T02:13:34Z','2026-10-15T02:14:59Z',85.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172595876,38657906287,1,4297562881687072844,7313142146399926102,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172595876','2026-10-15T02:13:35Z','2026-10-15T02:14:50Z',75.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172596722,38657906287,1,252907129527873164,1502040164224341507,8966257805102741743,'Integration (ubuntu:26.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172596722','2026-10-15T02:11:29Z','2026-10-15T03:10:56Z',3567.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(116172596817,38657906287,1,252907129527873164,7313142146399926102,8966257805102741743,'Integration (ubuntu:26.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172596817','2026-10-15T02:13:33Z','2026-10-15T02:15:06Z',93.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172596938,38657906287,1,252907129527873164,5278883307534541841,4097868688512300027,'Integration (ubuntu:26.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172596938','2026-10-15T02:19:09Z','2026-10-15T02:33:15Z',846.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116172597994,38657906287,1,39463913079077356,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.32-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172597994','2026-10-15T01:13:22Z','2026-10-15T01:15:07Z',105.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172612136,38657906287,1,1400677618049810108,1502040164224341507,4665677964644239986,'Integration (ubuntu:22.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172612136','2026-10-15T02:04:28Z','2026-10-15T02:50:40Z',2772.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(116172612536,38657906287,1,1400677618049810108,5278883307534541841,5095741496078584704,'Integration (ubuntu:22.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172612536','2026-10-15T02:18:42Z','2026-10-15T02:33:36Z',894.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116172631417,38657906287,1,7988720352579174466,1502040164224341507,4665677964644239986,'Integration (ubuntu:24.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172631417','2026-10-15T01:38:06Z','2026-10-15T02:20:00Z',2514.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(116172631725,38657906287,1,7988720352579174466,5278883307534541841,5095741496078584704,'Integration (ubuntu:24.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172631725','2026-10-15T02:06:53Z','2026-10-15T02:17:45Z',652.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116172644214,38657906287,1,5980816056462601041,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172644214','2026-10-15T03:38:21Z','2026-10-15T03:40:13Z',112.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172644612,38657906287,1,5980816056462601041,5278883307534541841,4097868688512300027,'Integration (ubuntu:22.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172644612','2026-10-15T02:31:35Z','2026-10-15T02:55:39Z',1444.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116172651379,38657906287,1,7548057081016589128,1221268159672579857,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.37-classic/edge) / tests/test_airgapped.py::test_airgapped_with_image_mirror','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172651379','2026-10-15T00:23:08Z','2026-10-15T00:35:45Z',757.0,'Run test_airgapped_with_image_mirror',13,1,'','','','','0e90cd6fe44a85cb',NULL);
INSERT INTO "jobs" VALUES(116172661227,38657906287,1,7548057081016589128,1502040164224341507,4665677964644239986,'Integration (ubuntu:22.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172661227','2026-10-15T02:57:25Z','2026-10-15T03:31:05Z',2020.0,'Run test_version_upgrades',14,1,'','','','','7296136bc38d37ff',NULL);
INSERT INTO "jobs" VALUES(116172661500,38657906287,1,7548057081016589128,5278883307534541841,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172661500','2026-10-15T02:27:04Z','2026-10-15T02:45:03Z',1079.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116172664815,38657906287,1,3106246734259514331,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172664815','2026-10-15T02:24:43Z','2026-10-15T02:26:08Z',85.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172665099,38657906287,1,3106246734259514331,7313142146399926102,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172665099','2026-10-15T02:20:35Z','2026-10-15T02:22:23Z',108.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172678406,38657906287,1,1091233360163381197,1502040164224341507,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.33-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172678406','2026-10-15T01:25:12Z','2026-10-15T01:26:47Z',95.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172678428,38657906287,1,1091233360163381197,7313142146399926102,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.33-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172678428','2026-10-15T01:29:49Z','2026-10-15T01:31:17Z',88.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172680776,38657906287,1,7591004629883704910,1502040164224341507,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.34-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172680776','2026-10-15T01:40:07Z','2026-10-15T01:41:42Z',95.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172681843,38657906287,1,7591004629883704910,7313142146399926102,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.34-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172681843','2026-10-15T01:53:41Z','2026-10-15T01:55:19Z',98.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116172684836,38657906287,1,7842329448642706937,1502040164224341507,4665677964644239986,'Integration (ubuntu:26.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172684836','2026-10-15T01:40:12Z','2026-10-15T02:27:06Z',2814.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(116172685768,38657906287,1,7842329448642706937,5278883307534541841,5095741496078584704,'Integration (ubuntu:26.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38657906287/job/116172685768','2026-10-15T02:09:02Z','2026-10-15T02:19:58Z',656.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116385933789,38724191713,1,8175600839354935094,0,3238640022474933235,'Docs linkcheck (release-1.36) / Run linkchecker','Docs linkcheck','https://github.com/canonical/k8s-snap/actions/runs/38724191713/job/116385933789','2026-10-15T11:00:06Z','2026-10-15T11:21:39Z',1293.0,'Run linkcheck',4,1,'','','','','53e161f93a3b80b6',NULL);
INSERT INTO "jobs" VALUES(116385934332,38724191713,1,8175600839354935094,0,3238640022474933235,'Docs linkcheck (release-1.32) / Run linkchecker','Docs linkcheck','https://github.com/canonical/k8s-snap/actions/runs/38724191713/job/116385934332','2026-10-15T11:00:06Z','2026-10-15T11:21:35Z',1289.0,'Run linkcheck',4,1,'','','','','53e161f93a3b80b6',NULL);
INSERT INTO "jobs" VALUES(116385935856,38724191713,1,8175600839354935094,0,3238640022474933235,'Docs linkcheck (release-1.33) / Run linkchecker','Docs linkcheck','https://github.com/canonical/k8s-snap/actions/runs/38724191713/job/116385935856','2026-10-15T11:00:06Z','2026-10-15T11:21:34Z',1288.0,'Run linkcheck',4,1,'','','','','53e161f93a3b80b6',NULL);
INSERT INTO "jobs" VALUES(116385936098,38724191713,1,8175600839354935094,0,3238640022474933235,'Docs linkcheck (release-1.34) / Run linkchecker','Docs linkcheck','https://github.com/canonical/k8s-snap/actions/runs/38724191713/job/116385936098','2026-10-15T11:00:06Z','2026-10-15T11:21:39Z',1293.0,'Run linkcheck',4,1,'','','','','53e161f93a3b80b6',NULL);
INSERT INTO "jobs" VALUES(116385939500,38724191713,1,8175600839354935094,0,3238640022474933235,'Docs linkcheck (release-1.37) / Run linkchecker','Docs linkcheck','https://github.com/canonical/k8s-snap/actions/runs/38724191713/job/116385939500','2026-10-15T11:00:07Z','2026-10-15T11:21:44Z',1297.0,'Run linkcheck',4,1,'','','','','53e161f93a3b80b6',NULL);
INSERT INTO "jobs" VALUES(116385943967,38724191713,1,8175600839354935094,0,3238640022474933235,'Docs linkcheck (release-1.35) / Run linkchecker','Docs linkcheck','https://github.com/canonical/k8s-snap/actions/runs/38724191713/job/116385943967','2026-10-15T11:00:08Z','2026-10-15T11:21:44Z',1296.0,'Run linkcheck',4,1,'','','','','53e161f93a3b80b6',NULL);
INSERT INTO "jobs" VALUES(116386063634,38724191713,1,252907129527873164,7660171653620483912,4097868688512300027,'CNCF conformance test (ubuntu:26.04, amd64, latest/edge) / tests/test_cncf_conformance.py::test_cncf_conformance','CNCF conformance test','https://github.com/canonical/k8s-snap/actions/runs/38724191713/job/116386063634','2026-10-15T11:00:25Z','2026-10-15T13:52:01Z',10296.0,'Run test_cncf_conformance',13,1,'','','','','edd44007115ea059',NULL);
INSERT INTO "jobs" VALUES(116386071337,38724191713,1,8644005367960536592,7660171653620483912,4097868688512300027,'CNCF conformance test (ubuntu:24.04, amd64, latest/edge) / tests/test_cncf_conformance.py::test_cncf_conformance','CNCF conformance test','https://github.com/canonical/k8s-snap/actions/runs/38724191713/job/116386071337','2026-10-15T11:00:26Z','2026-10-15T13:49:01Z',10115.0,'Run test_cncf_conformance',13,1,'','','','','edd44007115ea059',NULL);
INSERT INTO "jobs" VALUES(116386077892,38724191713,1,1779583852524739363,7660171653620483912,4097868688512300027,'CNCF conformance test (ubuntu:22.04, amd64, 1.36-classic/stable) / tests/test_cncf_conformance.py::test_cncf_conformance','CNCF conformance test','https://github.com/canonical/k8s-snap/actions/runs/38724191713/job/116386077892','2026-10-15T11:00:27Z','2026-10-15T11:03:44Z',197.0,'Download k8s-snap',6,NULL,'','','','',NULL,'external.snap-download');
INSERT INTO "jobs" VALUES(116386083944,38724191713,1,2370221460648390218,7660171653620483912,4097868688512300027,'CNCF conformance test (ubuntu:24.04, amd64, 1.36-classic/stable) / tests/test_cncf_conformance.py::test_cncf_conformance','CNCF conformance test','https://github.com/canonical/k8s-snap/actions/runs/38724191713/job/116386083944','2026-10-15T11:00:28Z','2026-10-15T11:02:08Z',100.0,'Download k8s-snap',6,NULL,'','','','',NULL,'external.snap-download');
INSERT INTO "jobs" VALUES(116386089116,38724191713,1,8220957159329979319,7503629074181835360,4097868688512300027,'Integration tests on FIPS machine (jammy, amd64, latest/edge) / tests/test_external_etcd.py::test_external_etcd','Integration tests on FIPS machine','https://github.com/canonical/k8s-snap/actions/runs/38724191713/job/116386089116','2026-10-15T11:00:55Z','2026-10-15T11:30:35Z',1780.0,'Run test_external_etcd',13,1,'','','','','f1ae9e093d594491',NULL);
INSERT INTO "jobs" VALUES(116386093632,38724191713,1,8220957159329979319,7313142146399926102,8966257805102741743,'Integration tests on FIPS machine (jammy, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration tests on FIPS machine','https://github.com/canonical/k8s-snap/actions/runs/38724191713/job/116386093632','2026-10-15T11:00:30Z','2026-10-15T11:02:47Z',137.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386101876,38724191713,1,5980816056462601041,7660171653620483912,4097868688512300027,'CNCF conformance test (ubuntu:22.04, amd64, latest/edge) / tests/test_cncf_conformance.py::test_cncf_conformance','CNCF conformance test','https://github.com/canonical/k8s-snap/actions/runs/38724191713/job/116386101876','2026-10-15T11:01:30Z','2026-10-15T13:59:02Z',10652.0,'Run test_cncf_conformance',13,1,'','','','','edd44007115ea059',NULL);
INSERT INTO "jobs" VALUES(116386103785,38724191713,1,7353609852708904873,7660171653620483912,4097868688512300027,'CNCF conformance test (ubuntu:26.04, amd64, 1.37-classic/stable) / tests/test_cncf_conformance.py::test_cncf_conformance','CNCF conformance test','https://github.com/canonical/k8s-snap/actions/runs/38724191713/job/116386103785','2026-10-15T11:01:40Z','2026-10-15T11:02:59Z',79.0,'Download k8s-snap',6,NULL,'','','','',NULL,'external.snap-download');
INSERT INTO "jobs" VALUES(116386105499,38724191713,1,6683147435384183865,7660171653620483912,4097868688512300027,'CNCF conformance test (ubuntu:22.04, amd64, 1.37-classic/stable) / tests/test_cncf_conformance.py::test_cncf_conformance','CNCF conformance test','https://github.com/canonical/k8s-snap/actions/runs/38724191713/job/116386105499','2026-10-15T11:01:51Z','2026-10-15T11:04:34Z',163.0,'Download k8s-snap',6,NULL,'','','','',NULL,'external.snap-download');
INSERT INTO "jobs" VALUES(116386119405,38724191713,1,7205917354559600615,7313142146399926102,8966257805102741743,'Spread tests across different datastores (amd64, latest/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Spread tests across different datastores','https://github.com/canonical/k8s-snap/actions/runs/38724191713/job/116386119405','2026-10-15T14:03:48Z','2026-10-15T14:05:27Z',99.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386134470,38724191713,1,4902742081088129638,7660171653620483912,4097868688512300027,'CNCF conformance test (ubuntu:26.04, amd64, 1.36-classic/stable) / tests/test_cncf_conformance.py::test_cncf_conformance','CNCF conformance test','https://github.com/canonical/k8s-snap/actions/runs/38724191713/job/116386134470','2026-10-15T11:02:43Z','2026-10-15T11:04:34Z',111.0,'Download k8s-snap',6,NULL,'','','','',NULL,'external.snap-download');
INSERT INTO "jobs" VALUES(116386139293,38724191713,1,2550693840202043947,7375150042962644134,4097868688512300027,'Integration tests on FIPS machine (noble, amd64, latest/edge) / tests/test_restart.py::test_restart','Integration tests on FIPS machine','https://github.com/canonical/k8s-snap/actions/runs/38724191713/job/116386139293','2026-10-15T11:05:15Z','2026-10-15T11:33:34Z',1699.0,'Run test_restart',13,1,'','','','','744894a2fd3c5e2c',NULL);
INSERT INTO "jobs" VALUES(116386143093,38724191713,1,2550693840202043947,7313142146399926102,8966257805102741743,'Integration tests on FIPS machine (noble, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration tests on FIPS machine','https://github.com/canonical/k8s-snap/actions/runs/38724191713/job/116386143093','2026-10-15T11:00:37Z','2026-10-15T11:03:04Z',147.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386143218,38724191713,1,2550693840202043947,1502040164224341507,8966257805102741743,'Integration tests on FIPS machine (noble, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration tests on FIPS machine','https://github.com/canonical/k8s-snap/actions/runs/38724191713/job/116386143218','2026-10-15T11:00:37Z','2026-10-15T11:06:10Z',333.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386149378,38724191713,1,8674595619230192579,7660171653620483912,4097868688512300027,'CNCF conformance test (ubuntu:24.04, amd64, 1.37-classic/stable) / tests/test_cncf_conformance.py::test_cncf_conformance','CNCF conformance test','https://github.com/canonical/k8s-snap/actions/runs/38724191713/job/116386149378','2026-10-15T11:05:56Z','2026-10-15T11:11:06Z',310.0,'Download k8s-snap',6,NULL,'','','','',NULL,'external.snap-download');
INSERT INTO "jobs" VALUES(116386208355,38724235406,1,2629401735963515257,1502040164224341507,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.32-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386208355','2026-10-15T12:04:38Z','2026-10-15T12:06:38Z',120.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386232782,38724235406,1,3106246734259514331,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386232782','2026-10-15T13:32:41Z','2026-10-15T13:34:26Z',105.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386233970,38724235406,1,3106246734259514331,7313142146399926102,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386233970','2026-10-15T13:36:28Z','2026-10-15T13:38:04Z',96.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386234043,38724235406,1,3106246734259514331,5278883307534541841,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386234043','2026-10-15T14:31:23Z','2026-10-15T14:48:58Z',1055.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116386237871,38724235406,1,3343702969574093153,1502040164224341507,4665677964644239986,'Integration (ubuntu:22.04, arm64, 1.32-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386237871','2026-10-15T12:08:20Z','2026-10-15T12:21:36Z',796.0,'Run test_version_upgrades',14,1,'','','','','7296136bc38d37ff',NULL);
INSERT INTO "jobs" VALUES(116386237954,38724235406,1,6587359407658800065,7313142146399926102,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.33-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386237954','2026-10-15T13:04:27Z','2026-10-15T13:06:14Z',107.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386238204,38724235406,1,5980816056462601041,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386238204','2026-10-15T14:45:49Z','2026-10-15T14:47:07Z',78.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386238482,38724235406,1,5980816056462601041,7313142146399926102,8966257805102741743,'Integration (ubuntu:22.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386238482','2026-10-15T14:46:56Z','2026-10-15T14:57:44Z',648.0,'Setup LXD',8,NULL,'','','','',NULL,'infra.provisioning.lxd');
INSERT INTO "jobs" VALUES(116386238503,38724235406,1,6587359407658800065,5278883307534541841,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.33-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386238503','2026-10-15T13:49:16Z','2026-10-15T14:16:02Z',1606.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116386254617,38724235406,1,9022218679442163638,7313142146399926102,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.34-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386254617','2026-10-15T13:29:49Z','2026-10-15T13:34:01Z',252.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386255631,38724235406,1,9022218679442163638,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.34-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386255631','2026-10-15T13:21:22Z','2026-10-15T13:23:04Z',102.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386257478,38724235406,1,9022218679442163638,5278883307534541841,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.34-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386257478','2026-10-15T14:25:00Z','2026-10-15T14:48:37Z',1417.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116386258238,38724235406,1,5008331583213847611,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386258238','2026-10-15T15:07:32Z','2026-10-15T15:11:55Z',263.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386258245,38724235406,1,5008331583213847611,7313142146399926102,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386258245','2026-10-15T15:09:15Z','2026-10-15T15:12:55Z',220.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386258433,38724235406,1,3745192708673609637,5278883307534541841,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.33-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386258433','2026-10-15T13:01:53Z','2026-10-15T13:20:00Z',1087.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116386258462,38724235406,1,3745192708673609637,7313142146399926102,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.33-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386258462','2026-10-15T12:40:29Z','2026-10-15T12:42:24Z',115.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386267312,38724235406,1,4305126623212367549,8236070923341823148,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.35-classic/edge) / tests/test_node_availability_zone.py::test_node_availability_zone[etcd-False]','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386267312','2026-10-15T13:10:13Z','2026-10-15T13:18:37Z',504.0,'Run test_node_availability_zone[etcd-False]',13,1,'','','','','73cf55cac38adedf',NULL);
INSERT INTO "jobs" VALUES(116386267761,38724235406,1,2229591086643684489,5278883307534541841,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.33-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386267761','2026-10-15T13:30:19Z','2026-10-15T13:49:24Z',1145.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116386270546,38724235406,1,4305126623212367549,5278883307534541841,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386270546','2026-10-15T14:11:11Z','2026-10-15T14:23:01Z',710.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116386271020,38724235406,1,3585026357146120001,1502040164224341507,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386271020','2026-10-15T14:06:47Z','2026-10-15T14:08:54Z',127.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386278103,38724235406,1,7591004629883704910,7313142146399926102,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.34-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386278103','2026-10-15T13:10:43Z','2026-10-15T13:12:41Z',118.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386278242,38724235406,1,7591004629883704910,5278883307534541841,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.34-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386278242','2026-10-15T14:01:08Z','2026-10-15T14:18:58Z',1070.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116386292699,38724235406,1,5021361477786912939,5278883307534541841,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.33-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386292699','2026-10-15T12:53:03Z','2026-10-15T13:05:02Z',719.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116386301130,38724235406,1,59183182177401916,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.32-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386301130','2026-10-15T12:45:12Z','2026-10-15T12:47:56Z',164.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386306310,38724235406,1,7424053804413737566,5278883307534541841,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.34-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386306310','2026-10-15T13:29:07Z','2026-10-15T13:42:25Z',798.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116386309152,38724235406,1,8422849808202953681,5278883307534541841,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386309152','2026-10-15T14:12:51Z','2026-10-15T14:24:04Z',673.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116386310857,38724235406,1,8644005367960536592,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386310857','2026-10-15T14:26:38Z','2026-10-15T14:28:22Z',104.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386311128,38724235406,1,8644005367960536592,7313142146399926102,8966257805102741743,'Integration (ubuntu:24.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386311128','2026-10-15T14:27:01Z','2026-10-15T14:28:38Z',97.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386312513,38724235406,1,7011107965064077919,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386312513','2026-10-15T15:18:53Z','2026-10-15T15:20:24Z',91.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386312804,38724235406,1,7011107965064077919,7313142146399926102,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386312804','2026-10-15T15:19:15Z','2026-10-15T15:22:28Z',193.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386313840,38724235406,1,4297562881687072844,1502040164224341507,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386313840','2026-10-15T14:29:32Z','2026-10-15T14:31:02Z',90.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386315726,38724235406,1,8021238233161230949,7313142146399926102,4665677964644239986,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386315726','2026-10-15T14:26:51Z','2026-10-15T15:19:24Z',3153.0,'Run test_version_downgrades_with_rollback',14,1,'','','','','8b9dd86abcd0a895',NULL);
INSERT INTO "jobs" VALUES(116386330553,38724235406,1,7941391798915017893,5278883307534541841,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.34-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386330553','2026-10-15T14:14:34Z','2026-10-15T14:33:44Z',1150.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116386350182,38724235406,1,8929005144597117276,1502040164224341507,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386350182','2026-10-15T14:39:11Z','2026-10-15T14:40:28Z',77.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386354780,38724235406,1,8929005144597117276,5278883307534541841,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386354780','2026-10-15T15:03:07Z','2026-10-15T15:18:44Z',937.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116386354975,38724235406,1,8929005144597117276,7313142146399926102,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386354975','2026-10-15T14:42:37Z','2026-10-15T14:44:31Z',114.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386356369,38724235406,1,5272601827007986976,1502040164224341507,4665677964644239986,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386356369','2026-10-15T13:57:27Z','2026-10-15T14:35:27Z',2280.0,'Run test_version_upgrades',14,1,'','','','','7296136bc38d37ff',NULL);
INSERT INTO "jobs" VALUES(116386357237,38724235406,1,5486988883917688915,5278883307534541841,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.34-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386357237','2026-10-15T13:56:06Z','2026-10-15T14:08:20Z',734.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116386357925,38724235406,1,7030317622236259600,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.34-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386357925','2026-10-15T13:12:05Z','2026-10-15T13:14:02Z',117.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386358361,38724235406,1,252907129527873164,7313142146399926102,8966257805102741743,'Integration (ubuntu:26.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386358361','2026-10-15T14:42:23Z','2026-10-15T14:44:23Z',120.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386363186,38724235406,1,7030317622236259600,5278883307534541841,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.34-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386363186','2026-10-15T14:23:25Z','2026-10-15T14:40:41Z',1036.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116386363431,38724235406,1,2520285257889381072,5521057603132540982,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.35-classic/edge) / tests/test_node_availability_zone.py::test_node_availability_zone[k8s-dqlite-True]','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386363431','2026-10-15T14:58:49Z','2026-10-15T15:01:37Z',168.0,'Setup LXD',7,NULL,'','','','',NULL,'infra.provisioning.lxd');
INSERT INTO "jobs" VALUES(116386363451,38724235406,1,2520285257889381072,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386363451','2026-10-15T15:04:01Z','2026-10-15T15:05:32Z',91.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386367832,38724235406,1,1091233360163381197,5278883307534541841,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.33-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386367832','2026-10-15T13:31:45Z','2026-10-15T13:49:18Z',1053.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116386368158,38724235406,1,1091233360163381197,7313142146399926102,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.33-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386368158','2026-10-15T12:55:58Z','2026-10-15T12:57:53Z',115.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386368222,38724235406,1,1091233360163381197,1502040164224341507,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.33-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386368222','2026-10-15T12:55:11Z','2026-10-15T12:57:11Z',120.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386368556,38724235406,1,2520285257889381072,7313142146399926102,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386368556','2026-10-15T15:09:20Z','2026-10-15T15:11:04Z',104.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386368685,38724235406,1,2520285257889381072,5278883307534541841,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386368685','2026-10-15T15:53:17Z','2026-10-15T16:17:54Z',1477.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116386371514,38724235406,1,5556432238529917213,5278883307534541841,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.33-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386371514','2026-10-15T13:13:23Z','2026-10-15T13:26:12Z',769.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(116386376258,38724235406,1,928970396406329016,7313142146399926102,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386376258','2026-10-15T14:44:41Z','2026-10-15T14:46:15Z',94.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386376312,38724235406,1,928970396406329016,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386376312','2026-10-15T14:44:39Z','2026-10-15T14:46:03Z',84.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(116386405428,38724235406,1,1847388962245827946,7313142146399926102,4665677964644239986,'Integration (ubuntu:22.04, arm64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386405428','2026-10-15T14:41:40Z','2026-10-15T15:17:09Z',2129.0,'Run test_version_downgrades_with_rollback',14,1,'','','','','baa0ed1c73cbdc79',NULL);
INSERT INTO "jobs" VALUES(116386405521,38724235406,1,1847388962245827946,5278883307534541841,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/38724235406/job/116386405521','2026-10-15T15:11:50Z','2026-10-15T15:30:28Z',1118.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(117539046394,39081428042,1,7011107965064077919,7313142146399926102,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539046394','2026-10-18T05:46:25Z','2026-10-18T06:01:28Z',903.0,'Run test_version_downgrades_with_rollback',14,1,'','','','','e0ac6b603e274f49',NULL);
INSERT INTO "jobs" VALUES(117539051480,39081428042,1,3106246734259514331,3143124657961596182,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.35-classic/edge) / tests/test_clustering.py::test_disa_stig_clustering','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539051480','2026-10-18T00:23:23Z','2026-10-18T00:38:12Z',889.0,'Run actions/upload-artifact@ea165f8d65b6e75b540449e92b4886f43607fa02',23,1,'','','','','753ae9e6b747fa57',NULL);
INSERT INTO "jobs" VALUES(117539052446,39081428042,1,8644005367960536592,5278883307534541841,4097868688512300027,'Integration (ubuntu:24.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539052446','2026-10-18T01:11:01Z','2026-10-18T01:28:39Z',1058.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(117539055728,39081428042,1,3106246734259514331,8236070923341823148,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.35-classic/edge) / tests/test_node_availability_zone.py::test_node_availability_zone[etcd-False]','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539055728','2026-10-18T01:01:34Z','2026-10-18T01:11:57Z',623.0,'Run test_node_availability_zone[etcd-False]',13,1,'','','','','73cf55cac38adedf',NULL);
INSERT INTO "jobs" VALUES(117539057269,39081428042,1,5245692204659922052,1502040164224341507,4665677964644239986,'Integration (ubuntu:24.04, arm64, 1.32-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539057269','2026-10-18T00:38:51Z','2026-10-18T00:49:48Z',657.0,'Run test_version_upgrades',14,1,'','','','','35868fe40d79058d',NULL);
INSERT INTO "jobs" VALUES(117539067980,39081428042,1,5980816056462601041,5996455134349631606,4097868688512300027,'Integration (ubuntu:22.04, amd64, latest/edge) / tests/test_external_certificates.py::test_vault_certificates','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539067980','2026-10-18T00:56:04Z','2026-10-18T01:10:33Z',869.0,'Run test_vault_certificates',13,1,'','','','','31bad0ec48a537c6',NULL);
INSERT INTO "jobs" VALUES(117539068135,39081428042,1,2520285257889381072,7313142146399926102,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539068135','2026-10-18T07:14:52Z','2026-10-18T08:09:20Z',3268.0,'Run test_version_downgrades_with_rollback',14,1,'','','','','e0ac6b603e274f49',NULL);
INSERT INTO "jobs" VALUES(117539070730,39081428042,1,252907129527873164,5278883307534541841,4097868688512300027,'Integration (ubuntu:26.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539070730','2026-10-18T01:11:14Z','2026-10-18T01:27:47Z',993.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(117539075362,39081428042,1,5008331583213847611,5278883307534541841,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539075362','2026-10-18T01:52:21Z','2026-10-18T02:16:40Z',1459.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(117539075433,39081428042,1,5008331583213847611,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539075433','2026-10-18T09:42:50Z','2026-10-18T10:23:57Z',2467.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(117539076192,39081428042,1,57491155393445239,1502040164224341507,4665677964644239986,'Integration (ubuntu:26.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539076192','2026-10-18T01:01:07Z','2026-10-18T01:35:02Z',2035.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(117539076231,39081428042,1,57491155393445239,8818946055540338257,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.37-classic/edge) / tests/test_user_config.py::test_no_unnecessary_helm_revisions','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539076231','2026-10-18T01:00:37Z','2026-10-18T01:50:37Z',3000.0,NULL,NULL,0,'','','','',NULL,'infra.runner.lost');
INSERT INTO "jobs" VALUES(117539076749,39081428042,1,57491155393445239,5278883307534541841,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539076749','2026-10-18T01:02:07Z','2026-10-18T01:12:54Z',647.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(117539079124,39081428042,1,8929005144597117276,5521057603132540982,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.35-classic/edge) / tests/test_node_availability_zone.py::test_node_availability_zone[k8s-dqlite-True]','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539079124','2026-10-18T01:04:17Z','2026-10-18T01:14:12Z',595.0,'Run test_node_availability_zone[k8s-dqlite-True]',13,1,'','','','','2807cefe257bd4ca',NULL);
INSERT INTO "jobs" VALUES(117539079933,39081428042,1,7988720352579174466,7756166567012155725,5095741496078584704,'Integration (ubuntu:24.04, arm64, latest/edge) / tests/test_clustering.py::test_node_join_succeeds_when_original_control_plane_is_down','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539079933','2026-10-18T00:33:01Z','2026-10-18T01:28:01Z',3300.0,NULL,NULL,0,'','','','',NULL,'infra.runner.lost');
INSERT INTO "jobs" VALUES(117539080659,39081428042,1,3585026357146120001,5278883307534541841,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539080659','2026-10-18T01:15:16Z','2026-10-18T01:29:24Z',848.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(117539082861,39081428042,1,5272601827007986976,6964673204891189809,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_join_cp_with_duplicate_name_rejected','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539082861','2026-10-18T00:36:22Z','2026-10-18T01:28:22Z',3120.0,NULL,NULL,0,'','','','',NULL,'infra.runner.lost');
INSERT INTO "jobs" VALUES(117539083828,39081428042,1,4861522181507758756,1502040164224341507,4665677964644239986,'Integration (ubuntu:24.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539083828','2026-10-18T01:02:30Z','2026-10-18T01:37:22Z',2092.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(117539083925,39081428042,1,7842329448642706937,5278883307534541841,5095741496078584704,'Integration (ubuntu:26.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539083925','2026-10-18T01:01:32Z','2026-10-18T01:12:17Z',645.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(117539083959,39081428042,1,7548057081016589128,1502040164224341507,4665677964644239986,'Integration (ubuntu:22.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539083959','2026-10-18T01:50:04Z','2026-10-18T02:28:06Z',2282.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(117539083967,39081428042,1,4861522181507758756,5278883307534541841,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539083967','2026-10-18T01:02:58Z','2026-10-18T01:14:02Z',664.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(117539084056,39081428042,1,7842329448642706937,1502040164224341507,4665677964644239986,'Integration (ubuntu:26.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539084056','2026-10-18T01:00:56Z','2026-10-18T01:44:28Z',2612.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(117539084232,39081428042,1,7548057081016589128,5278883307534541841,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539084232','2026-10-18T01:34:30Z','2026-10-18T01:52:38Z',1088.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(117539086198,39081428042,1,7988720352579174466,1502040164224341507,4665677964644239986,'Integration (ubuntu:24.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539086198','2026-10-18T01:04:12Z','2026-10-18T01:47:32Z',2600.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(117539086577,39081428042,1,7988720352579174466,5278883307534541841,5095741496078584704,'Integration (ubuntu:24.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539086577','2026-10-18T01:06:50Z','2026-10-18T01:17:31Z',641.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(117539087978,39081428042,1,5272601827007986976,7313142146399926102,4665677964644239986,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539087978','2026-10-18T01:06:10Z','2026-10-18T01:58:28Z',3138.0,'Run test_version_downgrades_with_rollback',14,1,'','','','','a934445a5476c39d',NULL);
INSERT INTO "jobs" VALUES(117539093404,39081428042,1,928970396406329016,5278883307534541841,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539093404','2026-10-18T01:18:43Z','2026-10-18T01:35:10Z',987.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(117539095723,39081428042,1,1400677618049810108,1502040164224341507,4665677964644239986,'Integration (ubuntu:22.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539095723','2026-10-18T01:42:05Z','2026-10-18T02:38:07Z',3362.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(117539096036,39081428042,1,1400677618049810108,5278883307534541841,5095741496078584704,'Integration (ubuntu:22.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539096036','2026-10-18T01:14:33Z','2026-10-18T01:28:38Z',845.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(117539132579,39081428042,1,8422849808202953681,2763647047582861381,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.35-classic/edge) / tests/test_network.py::test_network','Integration','https://github.com/canonical/k8s-snap/actions/runs/39081428042/job/117539132579','2026-10-18T00:54:07Z','2026-10-18T01:08:01Z',834.0,'Run actions/upload-artifact@ea165f8d65b6e75b540449e92b4886f43607fa02',23,1,'','','','','753ae9e6b747fa57',NULL);
INSERT INTO "jobs" VALUES(117828136968,39179160270,1,1939769318328537906,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828136968','2026-10-19T09:04:29Z','2026-10-19T09:06:11Z',102.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(117828140119,39179160270,1,8644005367960536592,7313142146399926102,8966257805102741743,'Integration (ubuntu:24.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828140119','2026-10-19T09:01:54Z','2026-10-19T09:15:23Z',809.0,'Run test_version_downgrades_with_rollback',14,1,'','','','','e0ac6b603e274f49',NULL);
INSERT INTO "jobs" VALUES(117828140124,39179160270,1,8644005367960536592,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828140124','2026-10-19T08:59:31Z','2026-10-19T09:00:59Z',88.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(117828141689,39179160270,1,39463913079077356,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.32-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828141689','2026-10-19T08:37:18Z','2026-10-19T08:38:49Z',91.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(117828145902,39179160270,1,5021361477786912939,1502040164224341507,4665677964644239986,'Integration (ubuntu:24.04, arm64, 1.33-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828145902','2026-10-19T00:51:37Z','2026-10-19T01:26:49Z',2112.0,'Run test_version_upgrades',14,1,'','','','','7296136bc38d37ff',NULL);
INSERT INTO "jobs" VALUES(117828146748,39179160270,1,1091233360163381197,7313142146399926102,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.33-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828146748','2026-10-19T08:42:04Z','2026-10-19T08:43:32Z',88.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(117828146777,39179160270,1,1091233360163381197,1502040164224341507,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.33-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828146777','2026-10-19T08:41:37Z','2026-10-19T08:43:12Z',95.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(117828151527,39179160270,1,928970396406329016,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828151527','2026-10-19T09:05:44Z','2026-10-19T09:07:51Z',127.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(117828151672,39179160270,1,928970396406329016,5278883307534541841,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828151672','2026-10-19T01:17:22Z','2026-10-19T01:32:08Z',886.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(117828155534,39179160270,1,8422849808202953681,3005577891002492348,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.35-classic/edge) / tests/test_ingress.py::test_ingress','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828155534','2026-10-19T00:47:57Z','2026-10-19T01:34:57Z',2820.0,NULL,NULL,0,'','','','',NULL,'infra.runner.lost');
INSERT INTO "jobs" VALUES(117828156785,39179160270,1,3106246734259514331,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828156785','2026-10-19T08:57:02Z','2026-10-19T09:45:10Z',2888.0,'Run test_version_upgrades',14,1,'','','','','080cc59d6f79599f',NULL);
INSERT INTO "jobs" VALUES(117828157085,39179160270,1,3106246734259514331,7313142146399926102,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828157085','2026-10-19T08:57:07Z','2026-10-19T09:08:17Z',670.0,'Run test_version_downgrades_with_rollback',14,1,'','','','','e0ac6b603e274f49',NULL);
INSERT INTO "jobs" VALUES(117828157708,39179160270,1,7842329448642706937,1502040164224341507,4665677964644239986,'Integration (ubuntu:26.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828157708','2026-10-19T01:05:31Z','2026-10-19T01:47:28Z',2517.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(117828162188,39179160270,1,57491155393445239,1502040164224341507,4665677964644239986,'Integration (ubuntu:26.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828162188','2026-10-19T01:06:36Z','2026-10-19T01:09:00Z',144.0,'Run test_version_upgrades',14,1,'','','','','a05776bd6c3fe80a',NULL);
INSERT INTO "jobs" VALUES(117828162196,39179160270,1,57491155393445239,5278883307534541841,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828162196','2026-10-19T01:07:28Z','2026-10-19T01:18:36Z',668.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(117828162199,39179160270,1,7988720352579174466,1502040164224341507,4665677964644239986,'Integration (ubuntu:24.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828162199','2026-10-19T01:04:58Z','2026-10-19T01:46:18Z',2480.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(117828165936,39179160270,1,1400677618049810108,1502040164224341507,4665677964644239986,'Integration (ubuntu:22.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828165936','2026-10-19T02:28:37Z','2026-10-19T03:11:38Z',2581.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(117828166286,39179160270,1,7011107965064077919,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828166286','2026-10-19T10:18:25Z','2026-10-19T10:19:50Z',85.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(117828166336,39179160270,1,7011107965064077919,7313142146399926102,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828166336','2026-10-19T10:18:58Z','2026-10-19T10:20:49Z',111.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(117828167166,39179160270,1,6587359407658800065,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.33-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828167166','2026-10-19T09:40:09Z','2026-10-19T09:41:54Z',105.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(117828169647,39179160270,1,5980816056462601041,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828169647','2026-10-19T07:57:06Z','2026-10-19T08:49:03Z',3117.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(117828172385,39179160270,1,8929005144597117276,2422760538260937780,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.35-classic/edge) / tests/test_node_availability_zone.py::test_node_availability_zone[etcd-True]','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828172385','2026-10-19T01:10:54Z','2026-10-19T01:22:49Z',715.0,'Run test_node_availability_zone[etcd-True]',13,1,'','','','','73cf55cac38adedf',NULL);
INSERT INTO "jobs" VALUES(117828173253,39179160270,1,8929005144597117276,1502040164224341507,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828173253','2026-10-19T09:17:35Z','2026-10-19T09:18:54Z',79.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(117828173456,39179160270,1,8257338556929292758,4550280296834891443,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_control_plane_nodes','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828173456','2026-10-19T00:28:40Z','2026-10-19T01:20:41Z',3121.0,NULL,NULL,0,'','','','',NULL,'infra.runner.lost');
INSERT INTO "jobs" VALUES(117828174973,39179160270,1,7548057081016589128,1502040164224341507,4665677964644239986,'Integration (ubuntu:22.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828174973','2026-10-19T02:28:55Z','2026-10-19T03:04:26Z',2131.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(117828175108,39179160270,1,7548057081016589128,5278883307534541841,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828175108','2026-10-19T01:32:18Z','2026-10-19T01:51:01Z',1123.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(117828177335,39179160270,1,4297562881687072844,1502040164224341507,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828177335','2026-10-19T09:21:15Z','2026-10-19T09:22:51Z',96.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(117828177496,39179160270,1,4297562881687072844,7313142146399926102,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828177496','2026-10-19T09:28:45Z','2026-10-19T09:30:11Z',86.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(117828197985,39179160270,1,3585026357146120001,1502040164224341507,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828197985','2026-10-19T09:25:14Z','2026-10-19T09:26:44Z',90.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(117828198139,39179160270,1,3585026357146120001,7313142146399926102,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828198139','2026-10-19T09:32:19Z','2026-10-19T09:33:54Z',95.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(117828198381,39179160270,1,3585026357146120001,5278883307534541841,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828198381','2026-10-19T01:21:13Z','2026-10-19T01:34:49Z',816.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(117828199982,39179160270,1,2520285257889381072,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828199982','2026-10-19T10:19:00Z','2026-10-19T10:20:43Z',103.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(117828200366,39179160270,1,2520285257889381072,7313142146399926102,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828200366','2026-10-19T10:21:37Z','2026-10-19T10:32:30Z',653.0,'Run test_version_downgrades_with_rollback',14,1,'','','','','338a064e4326070e',NULL);
INSERT INTO "jobs" VALUES(117828204978,39179160270,1,4861522181507758756,1502040164224341507,4665677964644239986,'Integration (ubuntu:24.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828204978','2026-10-19T01:08:37Z','2026-10-19T01:46:09Z',2252.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(117828205650,39179160270,1,4861522181507758756,5278883307534541841,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828205650','2026-10-19T01:10:34Z','2026-10-19T01:21:38Z',664.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(117828213539,39179160270,1,3745192708673609637,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.33-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828213539','2026-10-19T08:45:41Z','2026-10-19T08:47:27Z',106.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(117828213634,39179160270,1,3745192708673609637,7313142146399926102,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.33-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828213634','2026-10-19T08:46:18Z','2026-10-19T08:47:59Z',101.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(117828216803,39179160270,1,59183182177401916,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.32-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828216803','2026-10-19T08:52:10Z','2026-10-19T08:53:48Z',98.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(117828225802,39179160270,1,5008331583213847611,7313142146399926102,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828225802','2026-10-19T10:25:27Z','2026-10-19T10:26:57Z',90.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(117828225806,39179160270,1,5008331583213847611,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828225806','2026-10-19T10:22:54Z','2026-10-19T11:07:26Z',2672.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(117828225911,39179160270,1,5008331583213847611,5278883307534541841,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828225911','2026-10-19T02:03:34Z','2026-10-19T02:29:44Z',1570.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(117828249668,39179160270,1,7030317622236259600,7313142146399926102,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.34-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828249668','2026-10-19T08:55:58Z','2026-10-19T08:57:26Z',88.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(117828258388,39179160270,1,7350911824152760869,1502040164224341507,4665677964644239986,'Integration (ubuntu:26.04, arm64, 1.32-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828258388','2026-10-19T00:48:39Z','2026-10-19T01:01:19Z',760.0,'Run test_version_upgrades',14,1,'','','','','35868fe40d79058d',NULL);
INSERT INTO "jobs" VALUES(117828276398,39179160270,1,8021238233161230949,1502040164224341507,4665677964644239986,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828276398','2026-10-19T02:34:51Z','2026-10-19T03:10:05Z',2114.0,'Run test_version_upgrades',14,1,'','','','','7296136bc38d37ff',NULL);
INSERT INTO "jobs" VALUES(117828301107,39179160270,1,252907129527873164,1502040164224341507,8966257805102741743,'Integration (ubuntu:26.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828301107','2026-10-19T09:36:21Z','2026-10-19T09:37:50Z',89.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(117828301140,39179160270,1,252907129527873164,7313142146399926102,8966257805102741743,'Integration (ubuntu:26.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/39179160270/job/117828301140','2026-10-19T09:40:04Z','2026-10-19T09:41:41Z',97.0,'Install tox',10,1,'','','','','d87b7eabd6dd7094',NULL);
INSERT INTO "jobs" VALUES(118376948583,39345422766,1,7988720352579174466,1502040164224341507,4665677964644239986,'Integration (ubuntu:24.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118376948583','2026-10-20T07:50:26Z','2026-10-20T08:36:06Z',2740.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(118376989223,39345422766,1,39463913079077356,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.32-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118376989223','2026-10-20T00:52:55Z','2026-10-20T01:04:28Z',693.0,'Run test_version_upgrades',14,1,'','','','','de9d743139d8133c',NULL);
INSERT INTO "jobs" VALUES(118377122315,39345422766,1,3745192708673609637,7313142146399926102,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.33-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377122315','2026-10-20T01:08:01Z','2026-10-20T01:20:58Z',777.0,'Run test_version_downgrades_with_rollback',14,1,'','','','','e0ac6b603e274f49',NULL);
INSERT INTO "jobs" VALUES(118377161827,39345422766,1,2229591086643684489,1502040164224341507,4665677964644239986,'Integration (ubuntu:22.04, arm64, 1.33-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377161827','2026-10-20T07:31:14Z','2026-10-20T08:09:38Z',2304.0,'Run test_version_upgrades',14,1,'','','','','7296136bc38d37ff',NULL);
INSERT INTO "jobs" VALUES(118377191667,39345422766,1,928970396406329016,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377191667','2026-10-20T01:27:04Z','2026-10-20T01:55:22Z',1698.0,'Run test_version_upgrades',14,1,'','','','','7296136bc38d37ff',NULL);
INSERT INTO "jobs" VALUES(118377192135,39345422766,1,928970396406329016,5278883307534541841,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377192135','2026-10-20T02:11:23Z','2026-10-20T02:27:10Z',947.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(118377192705,39345422766,1,8644005367960536592,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377192705','2026-10-20T01:26:55Z','2026-10-20T02:10:06Z',2591.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(118377193394,39345422766,1,8644005367960536592,7313142146399926102,8966257805102741743,'Integration (ubuntu:24.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377193394','2026-10-20T01:27:38Z','2026-10-20T01:41:08Z',810.0,'Run test_version_downgrades_with_rollback',14,1,'','','','','e0ac6b603e274f49',NULL);
INSERT INTO "jobs" VALUES(118377210304,39345422766,1,7030317622236259600,7313142146399926102,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.34-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377210304','2026-10-20T01:14:58Z','2026-10-20T01:26:53Z',715.0,'Run test_version_downgrades_with_rollback',14,1,'','','','','e0ac6b603e274f49',NULL);
INSERT INTO "jobs" VALUES(118377217835,39345422766,1,5008331583213847611,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377217835','2026-10-20T03:52:05Z','2026-10-20T04:28:25Z',2180.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(118377217919,39345422766,1,5008331583213847611,5278883307534541841,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377217919','2026-10-20T02:50:47Z','2026-10-20T03:11:36Z',1249.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(118377244181,39345422766,1,7011107965064077919,6241472316856987584,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_containerd.py::test_containerd','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377244181','2026-10-20T00:56:54Z','2026-10-20T01:06:29Z',575.0,'Run test_containerd',13,1,'','','','','2968f86e61478acc',NULL);
INSERT INTO "jobs" VALUES(118377267415,39345422766,1,6587359407658800065,2218571649646182836,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.33-classic/edge) / tests/test_bootstrap.py::test_microk8s_installed','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377267415','2026-10-20T00:11:17Z','2026-10-20T00:20:20Z',543.0,'Run test_microk8s_installed',13,1,'','','','','7a7d07a706e36164',NULL);
INSERT INTO "jobs" VALUES(118377274542,39345422766,1,6587359407658800065,7313142146399926102,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.33-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377274542','2026-10-20T01:37:12Z','2026-10-20T02:25:05Z',2873.0,'Run test_version_downgrades_with_rollback',14,1,'','','','','e0ac6b603e274f49',NULL);
INSERT INTO "jobs" VALUES(118377286418,39345422766,1,7548057081016589128,1502040164224341507,4665677964644239986,'Integration (ubuntu:22.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377286418','2026-10-20T02:50:42Z','2026-10-20T03:28:24Z',2262.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(118377286801,39345422766,1,7548057081016589128,5278883307534541841,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377286801','2026-10-20T02:26:30Z','2026-10-20T02:45:04Z',1114.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(118377291277,39345422766,1,3585026357146120001,1502040164224341507,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377291277','2026-10-20T01:44:23Z','2026-10-20T02:29:40Z',2717.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(118377291585,39345422766,1,3585026357146120001,5278883307534541841,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377291585','2026-10-20T02:22:15Z','2026-10-20T02:34:35Z',740.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(118377302158,39345422766,1,4861522181507758756,5278883307534541841,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377302158','2026-10-20T01:21:40Z','2026-10-20T01:31:44Z',604.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(118377302175,39345422766,1,4861522181507758756,1502040164224341507,4665677964644239986,'Integration (ubuntu:24.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377302175','2026-10-20T07:51:01Z','2026-10-20T08:27:07Z',2166.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(118377314926,39345422766,1,2520285257889381072,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377314926','2026-10-20T03:55:13Z','2026-10-20T04:35:35Z',2422.0,'Run test_version_upgrades',14,1,'','','','','7296136bc38d37ff',NULL);
INSERT INTO "jobs" VALUES(118377332271,39345422766,1,252907129527873164,1502040164224341507,8966257805102741743,'Integration (ubuntu:26.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377332271','2026-10-20T01:51:53Z','2026-10-20T02:34:07Z',2534.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(118377336725,39345422766,1,9022218679442163638,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.34-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377336725','2026-10-20T03:02:49Z','2026-10-20T03:50:17Z',2848.0,'Run test_version_upgrades',14,1,'','','','','7296136bc38d37ff',NULL);
INSERT INTO "jobs" VALUES(118377340371,39345422766,1,57491155393445239,1502040164224341507,4665677964644239986,'Integration (ubuntu:26.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377340371','2026-10-20T07:51:26Z','2026-10-20T08:28:26Z',2220.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(118377340484,39345422766,1,57491155393445239,5278883307534541841,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377340484','2026-10-20T01:27:24Z','2026-10-20T01:38:11Z',647.0,'Run test_feature_upgrades_inplace',13,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(118377349102,39345422766,1,7941391798915017893,1502040164224341507,4665677964644239986,'Integration (ubuntu:22.04, arm64, 1.34-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377349102','2026-10-20T07:52:22Z','2026-10-20T08:34:33Z',2531.0,'Run test_version_upgrades',14,1,'','','','','bd6eaa1c1177a033',NULL);
INSERT INTO "jobs" VALUES(118377358979,39345422766,1,5980816056462601041,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377358979','2026-10-20T02:43:47Z','2026-10-20T03:30:53Z',2826.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(118377377327,39345422766,1,7842329448642706937,1502040164224341507,4665677964644239986,'Integration (ubuntu:26.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377377327','2026-10-20T01:54:10Z','2026-10-20T02:37:23Z',2593.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(118377390557,39345422766,1,1400677618049810108,1502040164224341507,4665677964644239986,'Integration (ubuntu:22.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/39345422766/job/118377390557','2026-10-20T08:43:23Z','2026-10-20T09:31:24Z',2881.0,'Run test_version_upgrades',14,1,'','','','','b2fdc843a67d0cf8',NULL);
INSERT INTO "jobs" VALUES(137406433705,45086465853,1,6587359407658800065,7928141063688976800,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.33-classic/edge) / tests/test_smoke.py::test_smoke','Integration','https://github.com/canonical/k8s-snap/actions/runs/45086465853/job/137406433705','2026-11-23T01:41:30Z','2026-11-23T01:53:59Z',749.0,'Run test_smoke',15,1,'','','','','73918cee14d0ded0',NULL);
INSERT INTO "jobs" VALUES(137406524500,45086465853,1,8929005144597117276,2710702283242608433,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.35-classic/edge) / tests/test_dns.py::test_dns_ha_rebalancing','Integration','https://github.com/canonical/k8s-snap/actions/runs/45086465853/job/137406524500','2026-11-23T00:55:45Z','2026-11-23T01:49:37Z',3232.0,'Run test_dns_ha_rebalancing',15,1,'','','','','5b0cad224c7cf13b',NULL);
INSERT INTO "jobs" VALUES(137406696374,45086465853,1,6285576038704721757,0,4097868688512300027,'Run performance tests for ubuntu:26.04-amd64 / Run performance test with first snap / e2e-tests','Run performance tests for ubuntu:26.04-amd64','https://github.com/canonical/k8s-snap/actions/runs/45086465853/job/137406696374','2026-11-23T00:13:11Z','2026-11-23T00:21:53Z',522.0,'Run all tests',15,1,'','','','','e76f676b00c7a5ca',NULL);
INSERT INTO "jobs" VALUES(137406781624,45086465853,1,4297562881687072844,5996455134349631606,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_external_certificates.py::test_vault_certificates','Integration','https://github.com/canonical/k8s-snap/actions/runs/45086465853/job/137406781624','2026-11-23T01:03:56Z','2026-11-23T01:14:31Z',635.0,'Run test_vault_certificates',15,1,'','','','','31bad0ec48a537c6',NULL);
INSERT INTO "jobs" VALUES(137406816109,45086465853,1,4861522181507758756,7313142146399926102,4665677964644239986,'Integration (ubuntu:24.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/45086465853/job/137406816109','2026-11-23T01:55:04Z','2026-11-23T02:52:57Z',3473.0,'Run test_version_downgrades_with_rollback',16,1,'','','','','52128313cf55b073',NULL);
INSERT INTO "jobs" VALUES(137406892771,45086465853,1,6285576038704721757,0,4097868688512300027,'Run performance tests for ubuntu:24.04-amd64 / Run performance test with first snap / e2e-tests','Run performance tests for ubuntu:24.04-amd64','https://github.com/canonical/k8s-snap/actions/runs/45086465853/job/137406892771','2026-11-23T00:22:53Z','2026-11-23T00:31:26Z',513.0,'Run all tests',15,1,'','','','','e76f676b00c7a5ca',NULL);
INSERT INTO "jobs" VALUES(137406933070,45086465853,1,4695633580312792876,0,5095741496078584704,'Run performance tests for ubuntu:22.04-arm64 / Run performance test with first snap / e2e-tests','Run performance tests for ubuntu:22.04-arm64','https://github.com/canonical/k8s-snap/actions/runs/45086465853/job/137406933070','2026-11-23T00:24:23Z','2026-11-23T00:39:04Z',881.0,'Run all tests',15,1,'','','','','e76f676b00c7a5ca',NULL);
INSERT INTO "jobs" VALUES(137416050654,45086465853,1,4695633580312792876,0,3238640022474933235,'Run performance tests for ubuntu:26.04-arm64 / Compare Performance Results','Run performance tests for ubuntu:26.04-arm64','https://github.com/canonical/k8s-snap/actions/runs/45086465853/job/137416050654','2026-11-23T00:37:00Z','2026-11-23T00:37:17Z',17.0,'Compare performance test results',8,1,'','','','','b23345bfac804d7b',NULL);
INSERT INTO "jobs" VALUES(137418163165,45086465853,1,4695633580312792876,0,3238640022474933235,'Run performance tests for ubuntu:24.04-arm64 / Compare Performance Results','Run performance tests for ubuntu:24.04-arm64','https://github.com/canonical/k8s-snap/actions/runs/45086465853/job/137418163165','2026-11-23T00:42:22Z','2026-11-23T00:42:38Z',16.0,'Compare performance test results',8,1,'','','','','b23345bfac804d7b',NULL);
INSERT INTO "jobs" VALUES(137419119432,45086465853,1,6285576038704721757,0,3238640022474933235,'Run performance tests for ubuntu:22.04-amd64 / Compare Performance Results','Run performance tests for ubuntu:22.04-amd64','https://github.com/canonical/k8s-snap/actions/runs/45086465853/job/137419119432','2026-11-23T00:46:58Z','2026-11-23T00:47:15Z',17.0,'Compare performance test results',8,1,'','','','','b23345bfac804d7b',NULL);
INSERT INTO "jobs" VALUES(138109596910,45293896009,1,7941391798915017893,7077401888159820349,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.34-classic/edge) / tests/test_feature_controller.py::test_feature_controller','Integration','https://github.com/canonical/k8s-snap/actions/runs/45293896009/job/138109596910','2026-11-24T00:47:30Z','2026-11-24T01:49:12Z',3702.0,'Run test_feature_controller',15,1,'','','','','7a4b63232208221d',NULL);
INSERT INTO "jobs" VALUES(138109994524,45293896009,1,5486988883917688915,2021453073612121776,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.34-classic/edge) / tests/test_config_propagation.py::test_config_propagation','Integration','https://github.com/canonical/k8s-snap/actions/runs/45293896009/job/138109994524','2026-11-24T00:32:32Z','2026-11-24T00:37:08Z',276.0,'Run test_config_propagation',15,1,'','','','','3edf2fe7bc127e88',NULL);
INSERT INTO "jobs" VALUES(138118579389,45293896009,1,6285576038704721757,0,3238640022474933235,'Run performance tests for ubuntu:26.04-amd64 / Compare Performance Results','Run performance tests for ubuntu:26.04-amd64','https://github.com/canonical/k8s-snap/actions/runs/45293896009/job/138118579389','2026-11-24T00:28:28Z','2026-11-24T00:28:50Z',22.0,'Compare performance test results',8,1,'','','','','b23345bfac804d7b',NULL);
INSERT INTO "jobs" VALUES(138121771657,45293896009,1,4695633580312792876,0,3238640022474933235,'Run performance tests for ubuntu:26.04-arm64 / Compare Performance Results','Run performance tests for ubuntu:26.04-arm64','https://github.com/canonical/k8s-snap/actions/runs/45293896009/job/138121771657','2026-11-24T00:30:39Z','2026-11-24T00:30:56Z',17.0,'Compare performance test results',8,1,'','','','','b23345bfac804d7b',NULL);
INSERT INTO "jobs" VALUES(138124280332,45293896009,1,4695633580312792876,0,3238640022474933235,'Run performance tests for ubuntu:24.04-arm64 / Compare Performance Results','Run performance tests for ubuntu:24.04-arm64','https://github.com/canonical/k8s-snap/actions/runs/45293896009/job/138124280332','2026-11-24T00:35:05Z','2026-11-24T00:35:23Z',18.0,'Compare performance test results',8,1,'','','','','b23345bfac804d7b',NULL);
INSERT INTO "jobs" VALUES(138124763688,45293896009,1,6285576038704721757,0,3238640022474933235,'Run performance tests for ubuntu:24.04-amd64 / Compare Performance Results','Run performance tests for ubuntu:24.04-amd64','https://github.com/canonical/k8s-snap/actions/runs/45293896009/job/138124763688','2026-11-24T00:37:24Z','2026-11-24T00:37:40Z',16.0,'Compare performance test results',8,1,'','','','','b23345bfac804d7b',NULL);
INSERT INTO "jobs" VALUES(138125410912,45293896009,1,6285576038704721757,0,3238640022474933235,'Run performance tests for ubuntu:22.04-amd64 / Compare Performance Results','Run performance tests for ubuntu:22.04-amd64','https://github.com/canonical/k8s-snap/actions/runs/45293896009/job/138125410912','2026-11-24T00:39:22Z','2026-11-24T00:39:40Z',18.0,'Compare performance test results',8,1,'','','','','b23345bfac804d7b',NULL);
INSERT INTO "jobs" VALUES(138126163389,45293896009,1,4695633580312792876,0,3238640022474933235,'Run performance tests for ubuntu:22.04-arm64 / Compare Performance Results','Run performance tests for ubuntu:22.04-arm64','https://github.com/canonical/k8s-snap/actions/runs/45293896009/job/138126163389','2026-11-24T00:43:01Z','2026-11-24T00:43:25Z',24.0,'Compare performance test results',8,1,'','','','','b23345bfac804d7b',NULL);
INSERT INTO "jobs" VALUES(138478285470,45403479776,1,6285576038704721757,0,4097868688512300027,'Run performance tests for ubuntu:22.04-amd64 / Run performance test with first snap / e2e-tests','Run performance tests for ubuntu:22.04-amd64','https://github.com/canonical/k8s-snap/actions/runs/45403479776/job/138478285470','2026-11-24T13:28:09Z','2026-11-24T13:39:24Z',675.0,'Run all tests',15,1,'','','','','e76f676b00c7a5ca',NULL);
INSERT INTO "jobs" VALUES(138478412693,45403479776,1,6285576038704721757,0,4097868688512300027,'Run performance tests for ubuntu:26.04-amd64 / Run performance test with first snap / e2e-tests','Run performance tests for ubuntu:26.04-amd64','https://github.com/canonical/k8s-snap/actions/runs/45403479776/job/138478412693','2026-11-24T13:28:17Z','2026-11-24T13:45:20Z',1023.0,'Run all tests',15,1,'','','','','e76f676b00c7a5ca',NULL);
INSERT INTO "jobs" VALUES(138478546004,45403479776,1,252907129527873164,6842633019881208620,4097868688512300027,'Integration (ubuntu:26.04, amd64, latest/edge) / tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_frr_k8s_bfd_lifecycle','Integration','https://github.com/canonical/k8s-snap/actions/runs/45403479776/job/138478546004','2026-11-24T15:30:00Z','2026-11-24T15:42:20Z',740.0,'Run test_loadbalancer_bgp_frr_k8s_bfd_lifecycle',15,1,'','','','','821695e3c5d3ff05',NULL);
INSERT INTO "jobs" VALUES(138478546962,45403479776,1,252907129527873164,7155530846453764700,4097868688512300027,'Integration (ubuntu:26.04, amd64, latest/edge) / tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_bfd_session','Integration','https://github.com/canonical/k8s-snap/actions/runs/45403479776/job/138478546962','2026-11-24T15:31:52Z','2026-11-24T15:49:40Z',1068.0,'Run test_loadbalancer_bgp_bfd_session',15,1,'','','','','eb8fa9ef8c5c6a46',NULL);
INSERT INTO "jobs" VALUES(138478590977,45403479776,1,5980816056462601041,6842633019881208620,4097868688512300027,'Integration (ubuntu:22.04, amd64, latest/edge) / tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_frr_k8s_bfd_lifecycle','Integration','https://github.com/canonical/k8s-snap/actions/runs/45403479776/job/138478590977','2026-11-24T15:41:17Z','2026-11-24T15:54:44Z',807.0,'Run test_loadbalancer_bgp_frr_k8s_bfd_lifecycle',15,1,'','','','','821695e3c5d3ff05',NULL);
INSERT INTO "jobs" VALUES(138478592443,45403479776,1,5980816056462601041,7155530846453764700,4097868688512300027,'Integration (ubuntu:22.04, amd64, latest/edge) / tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_bfd_session','Integration','https://github.com/canonical/k8s-snap/actions/runs/45403479776/job/138478592443','2026-11-24T15:42:43Z','2026-11-24T15:58:56Z',973.0,'Run test_loadbalancer_bgp_bfd_session',15,1,'','','','','eb8fa9ef8c5c6a46',NULL);
INSERT INTO "jobs" VALUES(138478628817,45403479776,1,4297562881687072844,7077401888159820349,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_feature_controller.py::test_feature_controller','Integration','https://github.com/canonical/k8s-snap/actions/runs/45403479776/job/138478628817','2026-11-24T14:57:26Z','2026-11-24T16:00:12Z',3766.0,'Run test_feature_controller',15,1,'','','','','7a4b63232208221d',NULL);
INSERT INTO "jobs" VALUES(138478654890,45403479776,1,8644005367960536592,6842633019881208620,4097868688512300027,'Integration (ubuntu:24.04, amd64, latest/edge) / tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_frr_k8s_bfd_lifecycle','Integration','https://github.com/canonical/k8s-snap/actions/runs/45403479776/job/138478654890','2026-11-24T15:33:27Z','2026-11-24T15:46:13Z',766.0,'Run test_loadbalancer_bgp_frr_k8s_bfd_lifecycle',15,1,'','','','','821695e3c5d3ff05',NULL);
INSERT INTO "jobs" VALUES(138478656283,45403479776,1,8644005367960536592,7155530846453764700,4097868688512300027,'Integration (ubuntu:24.04, amd64, latest/edge) / tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_bfd_session','Integration','https://github.com/canonical/k8s-snap/actions/runs/45403479776/job/138478656283','2026-11-24T15:34:06Z','2026-11-24T15:46:57Z',771.0,'Run test_loadbalancer_bgp_bfd_session',15,1,'','','','','eb8fa9ef8c5c6a46',NULL);
INSERT INTO "jobs" VALUES(138478742129,45403479776,1,7988720352579174466,6842633019881208620,5095741496078584704,'Integration (ubuntu:24.04, arm64, latest/edge) / tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_frr_k8s_bfd_lifecycle','Integration','https://github.com/canonical/k8s-snap/actions/runs/45403479776/job/138478742129','2026-11-24T15:24:46Z','2026-11-24T15:35:46Z',660.0,'Run test_loadbalancer_bgp_frr_k8s_bfd_lifecycle',15,1,'','','','','821695e3c5d3ff05',NULL);
INSERT INTO "jobs" VALUES(138478743427,45403479776,1,7988720352579174466,7155530846453764700,5095741496078584704,'Integration (ubuntu:24.04, arm64, latest/edge) / tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_bfd_session','Integration','https://github.com/canonical/k8s-snap/actions/runs/45403479776/job/138478743427','2026-11-24T15:28:22Z','2026-11-24T15:41:24Z',782.0,'Run test_loadbalancer_bgp_bfd_session',15,1,'','','','','eb8fa9ef8c5c6a46',NULL);
INSERT INTO "jobs" VALUES(138478911572,45403479776,1,7842329448642706937,6842633019881208620,5095741496078584704,'Integration (ubuntu:26.04, arm64, latest/edge) / tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_frr_k8s_bfd_lifecycle','Integration','https://github.com/canonical/k8s-snap/actions/runs/45403479776/job/138478911572','2026-11-24T15:28:18Z','2026-11-24T15:39:31Z',673.0,'Run test_loadbalancer_bgp_frr_k8s_bfd_lifecycle',15,1,'','','','','821695e3c5d3ff05',NULL);
INSERT INTO "jobs" VALUES(138478912430,45403479776,1,7842329448642706937,7155530846453764700,5095741496078584704,'Integration (ubuntu:26.04, arm64, latest/edge) / tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_bfd_session','Integration','https://github.com/canonical/k8s-snap/actions/runs/45403479776/job/138478912430','2026-11-24T15:30:53Z','2026-11-24T15:42:36Z',703.0,'Run test_loadbalancer_bgp_bfd_session',15,1,'','','','','eb8fa9ef8c5c6a46',NULL);
INSERT INTO "jobs" VALUES(138478961284,45403479776,1,1400677618049810108,6842633019881208620,5095741496078584704,'Integration (ubuntu:22.04, arm64, latest/edge) / tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_frr_k8s_bfd_lifecycle','Integration','https://github.com/canonical/k8s-snap/actions/runs/45403479776/job/138478961284','2026-11-24T15:30:09Z','2026-11-24T15:41:30Z',681.0,'Run test_loadbalancer_bgp_frr_k8s_bfd_lifecycle',15,1,'','','','','821695e3c5d3ff05',NULL);
INSERT INTO "jobs" VALUES(138478964121,45403479776,1,1400677618049810108,7155530846453764700,5095741496078584704,'Integration (ubuntu:22.04, arm64, latest/edge) / tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_bfd_session','Integration','https://github.com/canonical/k8s-snap/actions/runs/45403479776/job/138478964121','2026-11-24T15:33:54Z','2026-11-24T15:46:15Z',741.0,'Run test_loadbalancer_bgp_bfd_session',15,1,'','','','','eb8fa9ef8c5c6a46',NULL);
INSERT INTO "jobs" VALUES(138490952435,45403479776,1,4695633580312792876,0,3238640022474933235,'Run performance tests for ubuntu:22.04-arm64 / Compare Performance Results','Run performance tests for ubuntu:22.04-arm64','https://github.com/canonical/k8s-snap/actions/runs/45403479776/job/138490952435','2026-11-24T13:48:26Z','2026-11-24T13:48:42Z',16.0,'Compare performance test results',8,1,'','','','','b23345bfac804d7b',NULL);
INSERT INTO "jobs" VALUES(138493808313,45403479776,1,4695633580312792876,0,3238640022474933235,'Run performance tests for ubuntu:26.04-arm64 / Compare Performance Results','Run performance tests for ubuntu:26.04-arm64','https://github.com/canonical/k8s-snap/actions/runs/45403479776/job/138493808313','2026-11-24T13:55:54Z','2026-11-24T13:56:10Z',16.0,'Compare performance test results',8,1,'','','','','b23345bfac804d7b',NULL);
INSERT INTO "jobs" VALUES(138493936638,45403479776,1,4695633580312792876,0,3238640022474933235,'Run performance tests for ubuntu:24.04-arm64 / Compare Performance Results','Run performance tests for ubuntu:24.04-arm64','https://github.com/canonical/k8s-snap/actions/runs/45403479776/job/138493936638','2026-11-24T13:58:40Z','2026-11-24T13:58:56Z',16.0,'Compare performance test results',8,1,'','','','','b23345bfac804d7b',NULL);
INSERT INTO "jobs" VALUES(138494182480,45403479776,1,6285576038704721757,0,3238640022474933235,'Run performance tests for ubuntu:24.04-amd64 / Compare Performance Results','Run performance tests for ubuntu:24.04-amd64','https://github.com/canonical/k8s-snap/actions/runs/45403479776/job/138494182480','2026-11-24T14:00:05Z','2026-11-24T14:00:26Z',21.0,'Compare performance test results',8,1,'','','','','b23345bfac804d7b',NULL);
INSERT INTO "jobs" VALUES(138873114228,45514926115,1,39463913079077356,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.32-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873114228','2026-11-25T01:01:10Z','2026-11-25T01:03:19Z',129.0,'Run test_version_upgrades',16,1,'','','','','8a8179322e40f6ad',NULL);
INSERT INTO "jobs" VALUES(138873379087,45514926115,1,4297562881687072844,5946537373709334066,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_cleanup.py::test_containerd_base_dir_cli_flag','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873379087','2026-11-25T00:12:11Z','2026-11-25T00:20:40Z',509.0,'Run test_containerd_base_dir_cli_flag',15,1,'','','','','493c2cab7d5d0deb',NULL);
INSERT INTO "jobs" VALUES(138873379092,45514926115,1,4297562881687072844,1221268159672579857,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_airgapped.py::test_airgapped_with_image_mirror','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873379092','2026-11-25T00:12:30Z','2026-11-25T00:32:14Z',1184.0,'Run test_airgapped_with_image_mirror',15,1,'','','','','d5861ca66ee2d9b4',NULL);
INSERT INTO "jobs" VALUES(138873379109,45514926115,1,4297562881687072844,4248028288569174769,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_airgapped.py::test_airgapped_with_proxy','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873379109','2026-11-25T00:12:25Z','2026-11-25T00:29:56Z',1051.0,'Run test_airgapped_with_proxy',15,1,'','','','','f1f7aa514e976fc3',NULL);
INSERT INTO "jobs" VALUES(138873379113,45514926115,1,4297562881687072844,3336784062560493244,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_etcd_learner_promotion','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873379113','2026-11-25T00:36:57Z','2026-11-25T00:52:57Z',960.0,'Run test_etcd_learner_promotion',15,1,'','','','','bdbeeb32b7f81078',NULL);
INSERT INTO "jobs" VALUES(138873379130,45514926115,1,4297562881687072844,8089224025658792372,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_annotations.py::test_disable_separate_feature_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873379130','2026-11-25T00:12:20Z','2026-11-25T00:31:24Z',1144.0,'Run test_disable_separate_feature_upgrades',15,1,'','','','','bacb2e3f1e53eb91',NULL);
INSERT INTO "jobs" VALUES(138873379151,45514926115,1,4297562881687072844,1412056433934365957,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_concurrent_worker_membership_operations','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873379151','2026-11-25T00:43:20Z','2026-11-25T01:00:37Z',1037.0,'Run test_concurrent_worker_membership_operations',15,1,'','','','','092cc8cd74024629',NULL);
INSERT INTO "jobs" VALUES(138873379156,45514926115,1,4297562881687072844,6826525042822379381,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_concurrent_membership_restart_operations','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873379156','2026-11-25T00:44:09Z','2026-11-25T01:00:24Z',975.0,'Run test_concurrent_membership_restart_operations',15,1,'','','','','e444e8bbba287346',NULL);
INSERT INTO "jobs" VALUES(138873379162,45514926115,1,4297562881687072844,4550280296834891443,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_control_plane_nodes','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873379162','2026-11-25T00:35:08Z','2026-11-25T00:54:40Z',1172.0,'Run test_control_plane_nodes',15,1,'','','','','d49471bb9fa612d0',NULL);
INSERT INTO "jobs" VALUES(138873379169,45514926115,1,4297562881687072844,1287304177846722168,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_annotations.py::test_skip_services_stop_on_remove','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873379169','2026-11-25T00:12:38Z','2026-11-25T00:30:15Z',1057.0,'Run test_skip_services_stop_on_remove',15,1,'','','','','fdb5b251e1d6cbc4',NULL);
INSERT INTO "jobs" VALUES(138873379183,45514926115,1,4297562881687072844,4636070758974753331,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_mixed_concurrent_membership_operations','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873379183','2026-11-25T00:43:23Z','2026-11-25T01:01:38Z',1095.0,'Run test_mixed_concurrent_membership_operations',15,1,'','','','','0fd8ad952ddf64bc',NULL);
INSERT INTO "jobs" VALUES(138873379189,45514926115,1,4297562881687072844,2193181179406752005,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_cleanup.py::test_node_cleanup','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873379189','2026-11-25T00:12:35Z','2026-11-25T00:38:08Z',1533.0,'Run test_node_cleanup',15,1,'','','','','e6a0fc63534194b6',NULL);
INSERT INTO "jobs" VALUES(138873379206,45514926115,1,4297562881687072844,4826848027781065744,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_cleanup.py::test_node_cleanup_new_containerd_path','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873379206','2026-11-25T00:12:38Z','2026-11-25T00:27:11Z',873.0,'Run test_node_cleanup_new_containerd_path',15,1,'','','','','9cfe97983f3a5a69',NULL);
INSERT INTO "jobs" VALUES(138873379218,45514926115,1,4297562881687072844,3143124657961596182,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_disa_stig_clustering','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873379218','2026-11-25T00:42:27Z','2026-11-25T01:00:32Z',1085.0,'Run test_disa_stig_clustering',15,1,'','','','','d4bce8fad06b9fd4',NULL);
INSERT INTO "jobs" VALUES(138873379253,45514926115,1,4297562881687072844,7756166567012155725,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_node_join_succeeds_when_original_control_plane_is_down','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873379253','2026-11-25T00:47:07Z','2026-11-25T01:04:28Z',1041.0,'Run test_node_join_succeeds_when_original_control_plane_is_down',15,1,'','','','','aa6626357ef2c8c7',NULL);
INSERT INTO "jobs" VALUES(138873379310,45514926115,1,4297562881687072844,7068989555618619534,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_concurrent_cp_membership_operations','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873379310','2026-11-25T00:42:38Z','2026-11-25T01:00:16Z',1058.0,'Run test_concurrent_cp_membership_operations',15,1,'','','','','d48a71239753bf2b',NULL);
INSERT INTO "jobs" VALUES(138873379472,45514926115,1,4297562881687072844,8327346274532257147,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_worker_nodes','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873379472','2026-11-25T00:40:59Z','2026-11-25T00:58:41Z',1062.0,'Run test_worker_nodes',15,1,'','','','','f600814ee15ec650',NULL);
INSERT INTO "jobs" VALUES(138873379573,45514926115,1,4297562881687072844,4453464173578050782,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_annotations.py::test_no_remove','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873379573','2026-11-25T00:12:38Z','2026-11-25T00:31:04Z',1106.0,'Run test_no_remove',15,1,'','','','','f290de8f9597cab0',NULL);
INSERT INTO "jobs" VALUES(138873381423,45514926115,1,4297562881687072844,4509572574723864002,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_node_removal_during_concurrent_join','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873381423','2026-11-25T00:48:32Z','2026-11-25T01:06:44Z',1092.0,'Run test_node_removal_during_concurrent_join',15,1,'','','','','8f26075cf61e6819',NULL);
INSERT INTO "jobs" VALUES(138873381447,45514926115,1,4297562881687072844,5505640958385022528,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_join_with_custom_token_name','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873381447','2026-11-25T00:57:57Z','2026-11-25T01:14:37Z',1000.0,'Run test_join_with_custom_token_name',15,1,'','','','','cbb87f101d781266',NULL);
INSERT INTO "jobs" VALUES(138873381530,45514926115,1,4297562881687072844,8208524497391909673,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_cert_refresh','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873381530','2026-11-25T00:59:26Z','2026-11-25T01:16:44Z',1038.0,'Run test_cert_refresh',15,1,'','','','','1b353994352e5e1c',NULL);
INSERT INTO "jobs" VALUES(138873381572,45514926115,1,4297562881687072844,6964673204891189809,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_join_cp_with_duplicate_name_rejected','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873381572','2026-11-25T01:06:05Z','2026-11-25T01:23:40Z',1055.0,'Run test_join_cp_with_duplicate_name_rejected',15,1,'','','','','85c475198318f337',NULL);
INSERT INTO "jobs" VALUES(138873381663,45514926115,1,4297562881687072844,8531628513336458581,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_join_worker_with_duplicate_name_rejected','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873381663','2026-11-25T01:07:41Z','2026-11-25T01:25:26Z',1065.0,'Run test_join_worker_with_duplicate_name_rejected',15,1,'','','','','8f9308537dc725f6',NULL);
INSERT INTO "jobs" VALUES(138873381828,45514926115,1,4297562881687072844,2021453073612121776,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_config_propagation.py::test_config_propagation','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873381828','2026-11-25T01:08:14Z','2026-11-25T01:16:30Z',496.0,'Run test_config_propagation',15,1,'','','','','4de0d2421d8a2163',NULL);
INSERT INTO "jobs" VALUES(138873381870,45514926115,1,4297562881687072844,6241472316856987584,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_containerd.py::test_containerd','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873381870','2026-11-25T01:10:49Z','2026-11-25T01:26:38Z',949.0,'Run test_containerd',15,1,'','','','','e73dde44dd15cd9e',NULL);
INSERT INTO "jobs" VALUES(138873382369,45514926115,1,4297562881687072844,7785840330297230171,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_control_plane_taints.py::test_control_plane_taints','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873382369','2026-11-25T01:18:16Z','2026-11-25T01:23:57Z',341.0,'Run test_control_plane_taints',15,1,'','','','','3a64943759434bc6',NULL);
INSERT INTO "jobs" VALUES(138873383629,45514926115,1,4297562881687072844,4517989819913392630,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_dns.py::test_dns_cluster_dns_propagates_to_late_joiners','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873383629','2026-11-25T01:45:11Z','2026-11-25T02:02:34Z',1043.0,'Run test_dns_cluster_dns_propagates_to_late_joiners',15,1,'','','','','3c977e4dae1d062b',NULL);
INSERT INTO "jobs" VALUES(138873383645,45514926115,1,4297562881687072844,8098600479927501842,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_dns.py::test_dns','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873383645','2026-11-25T01:21:29Z','2026-11-25T01:38:55Z',1046.0,'Run test_dns',15,1,'','','','','3d989ad5fdd1cd63',NULL);
INSERT INTO "jobs" VALUES(138873383715,45514926115,1,4297562881687072844,5491939323726093949,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_external_certificates.py::test_vault_intermediate_ca','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873383715','2026-11-25T01:45:57Z','2026-11-25T01:53:28Z',451.0,'Run test_vault_intermediate_ca',15,1,'','','','','750c72b1432f00b1',NULL);
INSERT INTO "jobs" VALUES(138873383812,45514926115,1,4297562881687072844,2710702283242608433,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_dns.py::test_dns_ha_rebalancing','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873383812','2026-11-25T01:36:47Z','2026-11-25T01:53:50Z',1023.0,'Run test_dns_ha_rebalancing',15,1,'','','','','4965adefc632d5ea',NULL);
INSERT INTO "jobs" VALUES(138873383879,45514926115,1,4297562881687072844,5996455134349631606,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_external_certificates.py::test_vault_certificates','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873383879','2026-11-25T01:47:27Z','2026-11-25T02:06:47Z',1160.0,'Run test_vault_certificates',15,1,'','','','','7ccb62d90e0b2937',NULL);
INSERT INTO "jobs" VALUES(138873383971,45514926115,1,4297562881687072844,8228492247415688296,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_external_certificates.py::test_partial_refresh','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873383971','2026-11-25T01:47:45Z','2026-11-25T01:54:19Z',394.0,'Run test_partial_refresh',15,1,'','','','','2ddc73e81db98d31',NULL);
INSERT INTO "jobs" VALUES(138873384044,45514926115,1,4297562881687072844,7503629074181835360,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_external_etcd.py::test_external_etcd','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873384044','2026-11-25T01:56:49Z','2026-11-25T02:33:11Z',2182.0,'Run test_external_etcd',15,1,'','','','','025f8f4cf9ef8622',NULL);
INSERT INTO "jobs" VALUES(138873384206,45514926115,1,4297562881687072844,7077401888159820349,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_feature_controller.py::test_feature_controller','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873384206','2026-11-25T01:57:20Z','2026-11-25T02:58:53Z',3693.0,'Run test_feature_controller',15,1,'','','','','7a4b63232208221d',NULL);
INSERT INTO "jobs" VALUES(138873384425,45514926115,1,4297562881687072844,6614933435947409318,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_fips_images.py::test_fips_images','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873384425','2026-11-25T01:58:05Z','2026-11-25T02:13:53Z',948.0,'Run test_fips_images',15,1,'','','','','95a428acf20c068b',NULL);
INSERT INTO "jobs" VALUES(138873385815,45514926115,1,4297562881687072844,5754509363163597688,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_kubectl.py::test_kubectl','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873385815','2026-11-25T02:12:53Z','2026-11-25T02:29:45Z',1012.0,'Run test_kubectl',15,1,'','','','','bd966e24408fb449',NULL);
INSERT INTO "jobs" VALUES(138873385849,45514926115,1,4297562881687072844,3005577891002492348,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_ingress.py::test_ingress','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873385849','2026-11-25T02:06:38Z','2026-11-25T02:23:07Z',989.0,'Run test_ingress',15,1,'','','','','7e48f01ec3fcb24a',NULL);
INSERT INTO "jobs" VALUES(138873385855,45514926115,1,4297562881687072844,3479370045047642975,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_ipv4','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873385855','2026-11-25T02:13:17Z','2026-11-25T02:40:23Z',1626.0,'Run test_loadbalancer_ipv4',15,1,'','','','','4bc5285287e6aeae',NULL);
INSERT INTO "jobs" VALUES(138873385974,45514926115,1,4297562881687072844,1794786915324169134,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_gateway.py::test_gateway','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873385974','2026-11-25T01:58:58Z','2026-11-25T02:15:05Z',967.0,'Run test_gateway',15,1,'','','','','6c38f6786d8e8c0e',NULL);
INSERT INTO "jobs" VALUES(138873386055,45514926115,1,4297562881687072844,4841900647150525261,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_ipv6_only','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873386055','2026-11-25T02:13:46Z','2026-11-25T02:41:55Z',1689.0,'Run test_loadbalancer_ipv6_only',15,1,'','','','','d216e170608d6e51',NULL);
INSERT INTO "jobs" VALUES(138873386166,45514926115,1,4297562881687072844,7783867012484795177,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_ipv6_dualstack','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873386166','2026-11-25T02:16:24Z','2026-11-25T02:42:21Z',1557.0,'Run test_loadbalancer_ipv6_dualstack',15,1,'','','','','fcc5baae93435446',NULL);
INSERT INTO "jobs" VALUES(138873386309,45514926115,1,4297562881687072844,1704408318753147925,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_bgp_single_peer','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873386309','2026-11-25T02:19:49Z','2026-11-25T02:45:18Z',1529.0,'Run test_loadbalancer_bgp_single_peer',15,1,'','','','','66c60ea44e81ccf8',NULL);
INSERT INTO "jobs" VALUES(138873386361,45514926115,1,4297562881687072844,7244552992735704255,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_bgp_advertise_all_pools_annotation','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873386361','2026-11-25T02:25:02Z','2026-11-25T02:50:12Z',1510.0,'Run test_loadbalancer_bgp_advertise_all_pools_annotation',15,1,'','','','','f73f0cc1acb27f79',NULL);
INSERT INTO "jobs" VALUES(138873386402,45514926115,1,4297562881687072844,4528816879794418617,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_bgp_multi_peer_annotation','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873386402','2026-11-25T02:24:25Z','2026-11-25T02:49:16Z',1491.0,'Run test_loadbalancer_bgp_multi_peer_annotation',15,1,'','','','','35f73fbfa626fe68',NULL);
INSERT INTO "jobs" VALUES(138873387931,45514926115,1,4297562881687072844,6762723610637691384,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_bgp_annotation_peers_with_advertise_all_pools','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873387931','2026-11-25T02:32:05Z','2026-11-25T02:56:47Z',1482.0,'Run test_loadbalancer_bgp_annotation_peers_with_advertise_all_pools',15,1,'','','','','f3f4229ddd26290b',NULL);
INSERT INTO "jobs" VALUES(138873387974,45514926115,1,4297562881687072844,2763647047582861381,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_network.py::test_network','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873387974','2026-11-25T02:37:57Z','2026-11-25T02:55:52Z',1075.0,'Run test_network',15,1,'','','','','f2771e93e9d86af2',NULL);
INSERT INTO "jobs" VALUES(138873387991,45514926115,1,4297562881687072844,2202346266234481281,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_networking.py::test_ipv6_only_on_dualstack_infra','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873387991','2026-11-25T02:41:57Z','2026-11-25T03:03:37Z',1300.0,'Run test_ipv6_only_on_dualstack_infra',15,1,'','','','','62abb93c0ae8d7f7',NULL);
INSERT INTO "jobs" VALUES(138873388047,45514926115,1,4297562881687072844,2039451668356319422,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_metrics_server.py::test_metrics_server','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873388047','2026-11-25T02:36:12Z','2026-11-25T02:55:20Z',1148.0,'Run test_metrics_server',15,1,'','','','','0a66efd9a2002f65',NULL);
INSERT INTO "jobs" VALUES(138873388434,45514926115,1,4297562881687072844,7326153894705912225,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_networking.py::test_dual_nic','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873388434','2026-11-25T02:45:20Z','2026-11-25T03:01:51Z',991.0,'Run test_dual_nic',15,1,'','','','','6e8cb1c05407ad2f',NULL);
INSERT INTO "jobs" VALUES(138873388501,45514926115,1,4297562881687072844,7429979914946985454,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_networking.py::test_jumbo','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873388501','2026-11-25T02:42:23Z','2026-11-25T02:59:59Z',1056.0,'Run test_jumbo',15,1,'','','','','08c0bd527e13771e',NULL);
INSERT INTO "jobs" VALUES(138873388588,45514926115,1,4297562881687072844,2511144541952828183,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_networking.py::test_with_fan_networking','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873388588','2026-11-25T02:45:21Z','2026-11-25T03:01:56Z',995.0,'Run test_with_fan_networking',15,1,'','','','','4db1fda263e61c48',NULL);
INSERT INTO "jobs" VALUES(138873388968,45514926115,1,4297562881687072844,4558994298515762570,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_node_availability_zone.py::test_node_availability_zone[False]','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873388968','2026-11-25T02:49:18Z','2026-11-25T03:07:28Z',1090.0,'Run test_node_availability_zone[False]',15,1,'','','','','bb40ddc3376ea7c1',NULL);
INSERT INTO "jobs" VALUES(138873390114,45514926115,1,4297562881687072844,5285235281532089170,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_node_availability_zone.py::test_node_availability_zone[True]','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873390114','2026-11-25T02:50:14Z','2026-11-25T03:07:19Z',1025.0,'Run test_node_availability_zone[True]',15,1,'','','','','bb40ddc3376ea7c1',NULL);
INSERT INTO "jobs" VALUES(138873390265,45514926115,1,4297562881687072844,456567319283042404,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_node_taints.py::test_node_taints','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873390265','2026-11-25T02:55:22Z','2026-11-25T03:12:33Z',1031.0,'Run test_node_taints',15,1,'','','','','8be1893d8323d48e',NULL);
INSERT INTO "jobs" VALUES(138873390401,45514926115,1,4297562881687072844,7928141063688976800,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_smoke.py::test_smoke','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873390401','2026-11-25T02:55:54Z','2026-11-25T03:25:55Z',1801.0,'Run test_smoke',15,1,'','','','','dfeaf673308563b9',NULL);
INSERT INTO "jobs" VALUES(138873390406,45514926115,1,4297562881687072844,626283248852864754,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_snap_services.py::test_snap_services','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873390406','2026-11-25T02:56:49Z','2026-11-25T03:15:15Z',1106.0,'Run test_snap_services',15,1,'','','','','57a5fae672fe669b',NULL);
INSERT INTO "jobs" VALUES(138873390577,45514926115,1,4297562881687072844,3875043291561368943,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_storage.py::test_storage','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873390577','2026-11-25T02:58:54Z','2026-11-25T03:15:12Z',978.0,'Run test_storage',15,1,'','','','','00b444820009a354',NULL);
INSERT INTO "jobs" VALUES(138873390887,45514926115,1,4297562881687072844,1502040164224341507,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873390887','2026-11-25T03:01:57Z','2026-11-25T03:44:28Z',2551.0,'Run test_version_upgrades',16,1,'','','','','d0f909e833a5044a',NULL);
INSERT INTO "jobs" VALUES(138873390945,45514926115,1,4297562881687072844,8818946055540338257,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_user_config.py::test_no_unnecessary_helm_revisions','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873390945','2026-11-25T03:01:53Z','2026-11-25T03:17:51Z',958.0,'Run test_no_unnecessary_helm_revisions',15,1,'','','','','c4dc8d585d42733f',NULL);
INSERT INTO "jobs" VALUES(138873392601,45514926115,1,4297562881687072844,5278883307534541841,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873392601','2026-11-25T03:04:34Z','2026-11-25T03:31:01Z',1587.0,'Run test_feature_upgrades_inplace',15,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(138873453296,45514926115,1,928970396406329016,8818946055540338257,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / tests/test_user_config.py::test_no_unnecessary_helm_revisions','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873453296','2026-11-25T02:35:45Z','2026-11-25T02:39:01Z',196.0,'Run test_no_unnecessary_helm_revisions',15,1,'','','','','98c571d67e23aed8',NULL);
INSERT INTO "jobs" VALUES(138873469478,45514926115,1,1939769318328537906,3143124657961596182,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_disa_stig_clustering','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873469478','2026-11-25T00:37:29Z','2026-11-25T00:54:30Z',1021.0,'Run test_disa_stig_clustering',15,1,'','','','','d4bce8fad06b9fd4',NULL);
INSERT INTO "jobs" VALUES(138873469484,45514926115,1,1939769318328537906,4453464173578050782,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_annotations.py::test_no_remove','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873469484','2026-11-25T00:13:54Z','2026-11-25T00:21:44Z',470.0,'Run test_no_remove',15,1,'','','','','f290de8f9597cab0',NULL);
INSERT INTO "jobs" VALUES(138873469505,45514926115,1,1939769318328537906,3336784062560493244,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_etcd_learner_promotion','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873469505','2026-11-25T00:37:21Z','2026-11-25T00:54:14Z',1013.0,'Run test_etcd_learner_promotion',15,1,'','','','','bdbeeb32b7f81078',NULL);
INSERT INTO "jobs" VALUES(138873469529,45514926115,1,1939769318328537906,4550280296834891443,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_control_plane_nodes','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873469529','2026-11-25T00:36:25Z','2026-11-25T00:55:03Z',1118.0,'Run test_control_plane_nodes',15,1,'','','','','d49471bb9fa612d0',NULL);
INSERT INTO "jobs" VALUES(138873469532,45514926115,1,1939769318328537906,4248028288569174769,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_airgapped.py::test_airgapped_with_proxy','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873469532','2026-11-25T00:14:17Z','2026-11-25T00:30:52Z',995.0,'Run test_airgapped_with_proxy',15,1,'','','','','f1f7aa514e976fc3',NULL);
INSERT INTO "jobs" VALUES(138873469540,45514926115,1,1939769318328537906,2193181179406752005,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_cleanup.py::test_node_cleanup','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873469540','2026-11-25T00:14:18Z','2026-11-25T00:40:08Z',1550.0,'Run test_node_cleanup',15,1,'','','','','e6a0fc63534194b6',NULL);
INSERT INTO "jobs" VALUES(138873469541,45514926115,1,1939769318328537906,1221268159672579857,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_airgapped.py::test_airgapped_with_image_mirror','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873469541','2026-11-25T00:14:31Z','2026-11-25T00:34:51Z',1220.0,'Run test_airgapped_with_image_mirror',15,1,'','','','','d5861ca66ee2d9b4',NULL);
INSERT INTO "jobs" VALUES(138873469550,45514926115,1,1939769318328537906,8327346274532257147,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_worker_nodes','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873469550','2026-11-25T00:37:28Z','2026-11-25T00:56:35Z',1147.0,'Run test_worker_nodes',15,1,'','','','','f600814ee15ec650',NULL);
INSERT INTO "jobs" VALUES(138873469557,45514926115,1,1939769318328537906,5946537373709334066,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_cleanup.py::test_containerd_base_dir_cli_flag','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873469557','2026-11-25T00:14:22Z','2026-11-25T00:21:01Z',399.0,'Run test_containerd_base_dir_cli_flag',15,1,'','','','','493c2cab7d5d0deb',NULL);
INSERT INTO "jobs" VALUES(138873469559,45514926115,1,1939769318328537906,4826848027781065744,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_cleanup.py::test_node_cleanup_new_containerd_path','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873469559','2026-11-25T00:14:18Z','2026-11-25T00:21:25Z',427.0,'Run test_node_cleanup_new_containerd_path',15,1,'','','','','9cfe97983f3a5a69',NULL);
INSERT INTO "jobs" VALUES(138873469569,45514926115,1,1939769318328537906,6826525042822379381,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_concurrent_membership_restart_operations','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873469569','2026-11-25T00:46:16Z','2026-11-25T01:04:16Z',1080.0,'Run test_concurrent_membership_restart_operations',15,1,'','','','','e444e8bbba287346',NULL);
INSERT INTO "jobs" VALUES(138873469579,45514926115,1,1939769318328537906,4636070758974753331,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_mixed_concurrent_membership_operations','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873469579','2026-11-25T00:45:30Z','2026-11-25T01:02:32Z',1022.0,'Run test_mixed_concurrent_membership_operations',15,1,'','','','','0fd8ad952ddf64bc',NULL);
INSERT INTO "jobs" VALUES(138873469597,45514926115,1,1939769318328537906,7068989555618619534,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_concurrent_cp_membership_operations','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873469597','2026-11-25T00:43:13Z','2026-11-25T01:01:22Z',1089.0,'Run test_concurrent_cp_membership_operations',15,1,'','','','','d48a71239753bf2b',NULL);
INSERT INTO "jobs" VALUES(138873469599,45514926115,1,1939769318328537906,8089224025658792372,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_annotations.py::test_disable_separate_feature_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873469599','2026-11-25T00:14:25Z','2026-11-25T00:34:12Z',1187.0,'Run test_disable_separate_feature_upgrades',15,1,'','','','','bacb2e3f1e53eb91',NULL);
INSERT INTO "jobs" VALUES(138873469622,45514926115,1,1939769318328537906,1412056433934365957,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_concurrent_worker_membership_operations','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873469622','2026-11-25T00:44:33Z','2026-11-25T01:03:26Z',1133.0,'Run test_concurrent_worker_membership_operations',15,1,'','','','','092cc8cd74024629',NULL);
INSERT INTO "jobs" VALUES(138873469627,45514926115,1,1939769318328537906,1287304177846722168,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_annotations.py::test_skip_services_stop_on_remove','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873469627','2026-11-25T00:14:27Z','2026-11-25T00:33:06Z',1119.0,'Run test_skip_services_stop_on_remove',15,1,'','','','','fdb5b251e1d6cbc4',NULL);
INSERT INTO "jobs" VALUES(138873469649,45514926115,1,1939769318328537906,7756166567012155725,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_node_join_succeeds_when_original_control_plane_is_down','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873469649','2026-11-25T00:48:05Z','2026-11-25T01:06:16Z',1091.0,'Run test_node_join_succeeds_when_original_control_plane_is_down',15,1,'','','','','aa6626357ef2c8c7',NULL);
INSERT INTO "jobs" VALUES(138873471239,45514926115,1,1939769318328537906,4509572574723864002,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_node_removal_during_concurrent_join','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873471239','2026-11-25T00:50:09Z','2026-11-25T01:06:10Z',961.0,'Run test_node_removal_during_concurrent_join',15,1,'','','','','8f26075cf61e6819',NULL);
INSERT INTO "jobs" VALUES(138873471331,45514926115,1,1939769318328537906,5505640958385022528,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_join_with_custom_token_name','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873471331','2026-11-25T00:58:51Z','2026-11-25T01:16:53Z',1082.0,'Run test_join_with_custom_token_name',15,1,'','','','','cbb87f101d781266',NULL);
INSERT INTO "jobs" VALUES(138873471423,45514926115,1,1939769318328537906,8208524497391909673,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_cert_refresh','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873471423','2026-11-25T00:59:11Z','2026-11-25T01:16:53Z',1062.0,'Run test_cert_refresh',15,1,'','','','','1b353994352e5e1c',NULL);
INSERT INTO "jobs" VALUES(138873471641,45514926115,1,1939769318328537906,6964673204891189809,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_join_cp_with_duplicate_name_rejected','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873471641','2026-11-25T00:59:49Z','2026-11-25T01:18:38Z',1129.0,'Run test_join_cp_with_duplicate_name_rejected',15,1,'','','','','85c475198318f337',NULL);
INSERT INTO "jobs" VALUES(138873471644,45514926115,1,1939769318328537906,8531628513336458581,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_join_worker_with_duplicate_name_rejected','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873471644','2026-11-25T01:02:51Z','2026-11-25T01:20:04Z',1033.0,'Run test_join_worker_with_duplicate_name_rejected',15,1,'','','','','8f9308537dc725f6',NULL);
INSERT INTO "jobs" VALUES(138873471663,45514926115,1,1939769318328537906,2021453073612121776,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_config_propagation.py::test_config_propagation','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873471663','2026-11-25T01:14:56Z','2026-11-25T01:27:58Z',782.0,'Run test_config_propagation',15,1,'','','','','4de0d2421d8a2163',NULL);
INSERT INTO "jobs" VALUES(138873471686,45514926115,1,1939769318328537906,8814948320143085239,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_clustering_race.py::test_wrong_token_race','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873471686','2026-11-25T01:13:39Z','2026-11-25T01:21:29Z',470.0,'Run test_wrong_token_race',15,1,'','','','','170c68613040961c',NULL);
INSERT INTO "jobs" VALUES(138873471770,45514926115,1,1939769318328537906,6241472316856987584,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_containerd.py::test_containerd','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873471770','2026-11-25T01:16:19Z','2026-11-25T01:32:06Z',947.0,'Run test_containerd',15,1,'','','','','e73dde44dd15cd9e',NULL);
INSERT INTO "jobs" VALUES(138873472175,45514926115,1,1939769318328537906,7785840330297230171,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_control_plane_taints.py::test_control_plane_taints','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873472175','2026-11-25T01:20:55Z','2026-11-25T01:26:58Z',363.0,'Run test_control_plane_taints',15,1,'','','','','3a64943759434bc6',NULL);
INSERT INTO "jobs" VALUES(138873473269,45514926115,1,1939769318328537906,8098600479927501842,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_dns.py::test_dns','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873473269','2026-11-25T01:21:04Z','2026-11-25T01:37:55Z',1011.0,'Run test_dns',15,1,'','','','','3d989ad5fdd1cd63',NULL);
INSERT INTO "jobs" VALUES(138873473565,45514926115,1,1939769318328537906,4517989819913392630,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_dns.py::test_dns_cluster_dns_propagates_to_late_joiners','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873473565','2026-11-25T01:48:09Z','2026-11-25T02:05:41Z',1052.0,'Run test_dns_cluster_dns_propagates_to_late_joiners',15,1,'','','','','3c977e4dae1d062b',NULL);
INSERT INTO "jobs" VALUES(138873473697,45514926115,1,1939769318328537906,2710702283242608433,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_dns.py::test_dns_ha_rebalancing','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873473697','2026-11-25T01:43:15Z','2026-11-25T02:00:14Z',1019.0,'Run test_dns_ha_rebalancing',15,1,'','','','','4965adefc632d5ea',NULL);
INSERT INTO "jobs" VALUES(138873473776,45514926115,1,1939769318328537906,5491939323726093949,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_external_certificates.py::test_vault_intermediate_ca','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873473776','2026-11-25T01:48:41Z','2026-11-25T01:55:02Z',381.0,'Run test_vault_intermediate_ca',15,1,'','','','','750c72b1432f00b1',NULL);
INSERT INTO "jobs" VALUES(138873473936,45514926115,1,1939769318328537906,8228492247415688296,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_external_certificates.py::test_partial_refresh','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873473936','2026-11-25T01:51:47Z','2026-11-25T02:14:48Z',1381.0,'Run test_partial_refresh',15,1,'','','','','2ddc73e81db98d31',NULL);
INSERT INTO "jobs" VALUES(138873473940,45514926115,1,1939769318328537906,5996455134349631606,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_external_certificates.py::test_vault_certificates','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873473940','2026-11-25T01:50:32Z','2026-11-25T01:57:54Z',442.0,'Run test_vault_certificates',15,1,'','','','','7ccb62d90e0b2937',NULL);
INSERT INTO "jobs" VALUES(138873473978,45514926115,1,1939769318328537906,7077401888159820349,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_feature_controller.py::test_feature_controller','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873473978','2026-11-25T02:00:11Z','2026-11-25T03:01:46Z',3695.0,'Run test_feature_controller',15,1,'','','','','7a4b63232208221d',NULL);
INSERT INTO "jobs" VALUES(138873474013,45514926115,1,1939769318328537906,6614933435947409318,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_fips_images.py::test_fips_images','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873474013','2026-11-25T02:01:31Z','2026-11-25T02:17:14Z',943.0,'Run test_fips_images',15,1,'','','','','95a428acf20c068b',NULL);
INSERT INTO "jobs" VALUES(138873474149,45514926115,1,1939769318328537906,7503629074181835360,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_external_etcd.py::test_external_etcd','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873474149','2026-11-25T01:54:18Z','2026-11-25T02:29:54Z',2136.0,'Run test_external_etcd',15,1,'','','','','025f8f4cf9ef8622',NULL);
INSERT INTO "jobs" VALUES(138873474639,45514926115,1,1939769318328537906,1794786915324169134,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_gateway.py::test_gateway','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873474639','2026-11-25T02:03:26Z','2026-11-25T02:19:42Z',976.0,'Run test_gateway',15,1,'','','','','6c38f6786d8e8c0e',NULL);
INSERT INTO "jobs" VALUES(138873475123,45514926115,1,1939769318328537906,3005577891002492348,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_ingress.py::test_ingress','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873475123','2026-11-25T02:06:06Z','2026-11-25T02:21:38Z',932.0,'Run test_ingress',15,1,'','','','','7e48f01ec3fcb24a',NULL);
INSERT INTO "jobs" VALUES(138873475809,45514926115,1,1939769318328537906,5754509363163597688,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_kubectl.py::test_kubectl','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873475809','2026-11-25T02:14:13Z','2026-11-25T02:31:17Z',1024.0,'Run test_kubectl',15,1,'','','','','bd966e24408fb449',NULL);
INSERT INTO "jobs" VALUES(138873475886,45514926115,1,1939769318328537906,3479370045047642975,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_ipv4','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873475886','2026-11-25T02:15:22Z','2026-11-25T02:41:17Z',1555.0,'Run test_loadbalancer_ipv4',15,1,'','','','','4bc5285287e6aeae',NULL);
INSERT INTO "jobs" VALUES(138873475896,45514926115,1,1939769318328537906,1704408318753147925,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_bgp_single_peer','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873475896','2026-11-25T02:24:53Z','2026-11-25T02:49:30Z',1477.0,'Run test_loadbalancer_bgp_single_peer',15,1,'','','','','66c60ea44e81ccf8',NULL);
INSERT INTO "jobs" VALUES(138873475920,45514926115,1,1939769318328537906,4841900647150525261,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_ipv6_only','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873475920','2026-11-25T02:15:33Z','2026-11-25T02:41:14Z',1541.0,'Run test_loadbalancer_ipv6_only',15,1,'','','','','d216e170608d6e51',NULL);
INSERT INTO "jobs" VALUES(138873476007,45514926115,1,1939769318328537906,7783867012484795177,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_ipv6_dualstack','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873476007','2026-11-25T02:19:09Z','2026-11-25T02:44:56Z',1547.0,'Run test_loadbalancer_ipv6_dualstack',15,1,'','','','','fcc5baae93435446',NULL);
INSERT INTO "jobs" VALUES(138873476164,45514926115,1,1939769318328537906,4528816879794418617,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_bgp_multi_peer_annotation','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873476164','2026-11-25T02:26:00Z','2026-11-25T02:50:41Z',1481.0,'Run test_loadbalancer_bgp_multi_peer_annotation',15,1,'','','','','35f73fbfa626fe68',NULL);
INSERT INTO "jobs" VALUES(138873476232,45514926115,1,1939769318328537906,6762723610637691384,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_bgp_annotation_peers_with_advertise_all_pools','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873476232','2026-11-25T02:29:42Z','2026-11-25T02:55:44Z',1562.0,'Run test_loadbalancer_bgp_annotation_peers_with_advertise_all_pools',15,1,'','','','','f3f4229ddd26290b',NULL);
INSERT INTO "jobs" VALUES(138873476246,45514926115,1,1939769318328537906,7244552992735704255,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_bgp_advertise_all_pools_annotation','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873476246','2026-11-25T02:27:48Z','2026-11-25T02:52:42Z',1494.0,'Run test_loadbalancer_bgp_advertise_all_pools_annotation',15,1,'','','','','f73f0cc1acb27f79',NULL);
INSERT INTO "jobs" VALUES(138873476643,45514926115,1,1939769318328537906,2039451668356319422,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_metrics_server.py::test_metrics_server','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873476643','2026-11-25T02:36:23Z','2026-11-25T02:54:23Z',1080.0,'Run test_metrics_server',15,1,'','','','','0a66efd9a2002f65',NULL);
INSERT INTO "jobs" VALUES(138873477057,45514926115,1,1939769318328537906,2763647047582861381,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_network.py::test_network','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873477057','2026-11-25T02:37:20Z','2026-11-25T02:54:05Z',1005.0,'Run test_network',15,1,'','','','','f2771e93e9d86af2',NULL);
INSERT INTO "jobs" VALUES(138873478141,45514926115,1,1939769318328537906,2202346266234481281,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_networking.py::test_ipv6_only_on_dualstack_infra','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873478141','2026-11-25T02:41:18Z','2026-11-25T02:49:36Z',498.0,'Run test_ipv6_only_on_dualstack_infra',15,1,'','','','','62abb93c0ae8d7f7',NULL);
INSERT INTO "jobs" VALUES(138873478249,45514926115,1,1939769318328537906,7429979914946985454,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_networking.py::test_jumbo','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873478249','2026-11-25T02:44:59Z','2026-11-25T03:02:45Z',1066.0,'Run test_jumbo',15,1,'','','','','08c0bd527e13771e',NULL);
INSERT INTO "jobs" VALUES(138873478372,45514926115,1,1939769318328537906,2511144541952828183,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_networking.py::test_with_fan_networking','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873478372','2026-11-25T02:49:32Z','2026-11-25T03:06:28Z',1016.0,'Run test_with_fan_networking',15,1,'','','','','4db1fda263e61c48',NULL);
INSERT INTO "jobs" VALUES(138873478385,45514926115,1,1939769318328537906,7326153894705912225,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_networking.py::test_dual_nic','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873478385','2026-11-25T02:47:10Z','2026-11-25T03:04:32Z',1042.0,'Run test_dual_nic',15,1,'','','','','6e8cb1c05407ad2f',NULL);
INSERT INTO "jobs" VALUES(138873478827,45514926115,1,1939769318328537906,4558994298515762570,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_node_availability_zone.py::test_node_availability_zone[False]','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873478827','2026-11-25T02:49:38Z','2026-11-25T03:08:27Z',1129.0,'Run test_node_availability_zone[False]',15,1,'','','','','bb40ddc3376ea7c1',NULL);
INSERT INTO "jobs" VALUES(138873479043,45514926115,1,1939769318328537906,5285235281532089170,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_node_availability_zone.py::test_node_availability_zone[True]','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873479043','2026-11-25T02:50:43Z','2026-11-25T03:08:33Z',1070.0,'Run test_node_availability_zone[True]',15,1,'','','','','bb40ddc3376ea7c1',NULL);
INSERT INTO "jobs" VALUES(138873479405,45514926115,1,1939769318328537906,456567319283042404,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_node_taints.py::test_node_taints','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873479405','2026-11-25T02:52:44Z','2026-11-25T03:09:46Z',1022.0,'Run test_node_taints',15,1,'','','','','8be1893d8323d48e',NULL);
INSERT INTO "jobs" VALUES(138873479886,45514926115,1,1939769318328537906,7928141063688976800,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_smoke.py::test_smoke','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873479886','2026-11-25T02:54:07Z','2026-11-25T03:25:11Z',1864.0,'Run test_smoke',15,1,'','','','','dfeaf673308563b9',NULL);
INSERT INTO "jobs" VALUES(138873480007,45514926115,1,1939769318328537906,626283248852864754,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_snap_services.py::test_snap_services','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873480007','2026-11-25T02:54:25Z','2026-11-25T03:10:52Z',987.0,'Run test_snap_services',15,1,'','','','','57a5fae672fe669b',NULL);
INSERT INTO "jobs" VALUES(138873480153,45514926115,1,1939769318328537906,3875043291561368943,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_storage.py::test_storage','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873480153','2026-11-25T02:55:47Z','2026-11-25T03:11:39Z',952.0,'Run test_storage',15,1,'','','','','00b444820009a354',NULL);
INSERT INTO "jobs" VALUES(138873480247,45514926115,1,1939769318328537906,8818946055540338257,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_user_config.py::test_no_unnecessary_helm_revisions','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873480247','2026-11-25T03:02:47Z','2026-11-25T03:18:27Z',940.0,'Run test_no_unnecessary_helm_revisions',15,1,'','','','','c4dc8d585d42733f',NULL);
INSERT INTO "jobs" VALUES(138873480383,45514926115,1,1939769318328537906,1502040164224341507,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873480383','2026-11-25T03:14:58Z','2026-11-25T03:54:48Z',2390.0,'Run test_version_upgrades',16,1,'','','','','c91aba6f97aa36b1',NULL);
INSERT INTO "jobs" VALUES(138873480751,45514926115,1,1939769318328537906,5278883307534541841,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873480751','2026-11-25T03:07:21Z','2026-11-25T03:33:23Z',1562.0,'Run test_feature_upgrades_inplace',15,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(138873482945,45514926115,1,4297562881687072844,8814948320143085239,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_clustering_race.py::test_wrong_token_race','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873482945','2026-11-25T01:08:05Z','2026-11-25T01:15:35Z',450.0,'Run test_wrong_token_race',15,1,'','','','','170c68613040961c',NULL);
INSERT INTO "jobs" VALUES(138873502355,45514926115,1,7842329448642706937,7155530846453764700,5095741496078584704,'Integration (ubuntu:26.04, arm64, latest/edge) / tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_bfd_session','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873502355','2026-11-25T01:58:09Z','2026-11-25T02:05:41Z',452.0,'Run test_loadbalancer_bgp_bfd_session',15,1,'','','','','eb8fa9ef8c5c6a46',NULL);
INSERT INTO "jobs" VALUES(138873767126,45514926115,1,8257338556929292758,4550280296834891443,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_control_plane_nodes','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873767126','2026-11-25T00:40:36Z','2026-11-25T00:56:50Z',974.0,'Run test_control_plane_nodes',15,1,'','','','','d49471bb9fa612d0',NULL);
INSERT INTO "jobs" VALUES(138873767136,45514926115,1,8257338556929292758,7068989555618619534,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_concurrent_cp_membership_operations','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873767136','2026-11-25T00:47:18Z','2026-11-25T01:02:43Z',925.0,'Run test_concurrent_cp_membership_operations',15,1,'','','','','d48a71239753bf2b',NULL);
INSERT INTO "jobs" VALUES(138873767145,45514926115,1,8257338556929292758,5946537373709334066,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_cleanup.py::test_containerd_base_dir_cli_flag','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873767145','2026-11-25T00:22:02Z','2026-11-25T00:26:49Z',287.0,'Run test_containerd_base_dir_cli_flag',15,1,'','','','','493c2cab7d5d0deb',NULL);
INSERT INTO "jobs" VALUES(138873767150,45514926115,1,8257338556929292758,4453464173578050782,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_annotations.py::test_no_remove','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873767150','2026-11-25T00:22:32Z','2026-11-25T00:27:40Z',308.0,'Run test_no_remove',15,1,'','','','','f290de8f9597cab0',NULL);
INSERT INTO "jobs" VALUES(138873767165,45514926115,1,8257338556929292758,4636070758974753331,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_mixed_concurrent_membership_operations','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873767165','2026-11-25T00:49:06Z','2026-11-25T01:04:29Z',923.0,'Run test_mixed_concurrent_membership_operations',15,1,'','','','','0fd8ad952ddf64bc',NULL);
INSERT INTO "jobs" VALUES(138873767185,45514926115,1,8257338556929292758,1412056433934365957,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_concurrent_worker_membership_operations','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873767185','2026-11-25T00:48:30Z','2026-11-25T01:03:58Z',928.0,'Run test_concurrent_worker_membership_operations',15,1,'','','','','092cc8cd74024629',NULL);
INSERT INTO "jobs" VALUES(138873767189,45514926115,1,8257338556929292758,6826525042822379381,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_concurrent_membership_restart_operations','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873767189','2026-11-25T00:53:33Z','2026-11-25T01:09:25Z',952.0,'Run test_concurrent_membership_restart_operations',15,1,'','','','','e444e8bbba287346',NULL);
INSERT INTO "jobs" VALUES(138873767198,45514926115,1,8257338556929292758,8089224025658792372,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_annotations.py::test_disable_separate_feature_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873767198','2026-11-25T00:23:07Z','2026-11-25T00:39:05Z',958.0,'Run test_disable_separate_feature_upgrades',15,1,'','','','','bacb2e3f1e53eb91',NULL);
INSERT INTO "jobs" VALUES(138873767204,45514926115,1,8257338556929292758,2193181179406752005,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_cleanup.py::test_node_cleanup','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873767204','2026-11-25T00:22:36Z','2026-11-25T00:47:05Z',1469.0,'Run test_node_cleanup',15,1,'','','','','e6a0fc63534194b6',NULL);
INSERT INTO "jobs" VALUES(138873767217,45514926115,1,8257338556929292758,1287304177846722168,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_annotations.py::test_skip_services_stop_on_remove','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873767217','2026-11-25T00:23:15Z','2026-11-25T00:46:26Z',1391.0,'Run test_skip_services_stop_on_remove',15,1,'','','','','fdb5b251e1d6cbc4',NULL);
INSERT INTO "jobs" VALUES(138873767233,45514926115,1,8257338556929292758,8327346274532257147,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_worker_nodes','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873767233','2026-11-25T00:40:50Z','2026-11-25T00:57:16Z',986.0,'Run test_worker_nodes',15,1,'','','','','f600814ee15ec650',NULL);
INSERT INTO "jobs" VALUES(138873767238,45514926115,1,8257338556929292758,7756166567012155725,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_node_join_succeeds_when_original_control_plane_is_down','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873767238','2026-11-25T00:54:18Z','2026-11-25T01:10:48Z',990.0,'Run test_node_join_succeeds_when_original_control_plane_is_down',15,1,'','','','','aa6626357ef2c8c7',NULL);
INSERT INTO "jobs" VALUES(138873767257,45514926115,1,8257338556929292758,4826848027781065744,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_cleanup.py::test_node_cleanup_new_containerd_path','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873767257','2026-11-25T00:23:08Z','2026-11-25T00:41:46Z',1118.0,'Run test_node_cleanup_new_containerd_path',15,1,'','','','','9cfe97983f3a5a69',NULL);
INSERT INTO "jobs" VALUES(138873767260,45514926115,1,8257338556929292758,1221268159672579857,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_airgapped.py::test_airgapped_with_image_mirror','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873767260','2026-11-25T00:23:13Z','2026-11-25T00:40:36Z',1043.0,'Run test_airgapped_with_image_mirror',15,1,'','','','','d5861ca66ee2d9b4',NULL);
INSERT INTO "jobs" VALUES(138873767268,45514926115,1,8257338556929292758,3143124657961596182,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_disa_stig_clustering','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873767268','2026-11-25T00:47:13Z','2026-11-25T01:03:52Z',999.0,'Run test_disa_stig_clustering',15,1,'','','','','d4bce8fad06b9fd4',NULL);
INSERT INTO "jobs" VALUES(138873767292,45514926115,1,8257338556929292758,4248028288569174769,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_airgapped.py::test_airgapped_with_proxy','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873767292','2026-11-25T00:23:16Z','2026-11-25T00:38:39Z',923.0,'Run test_airgapped_with_proxy',15,1,'','','','','f1f7aa514e976fc3',NULL);
INSERT INTO "jobs" VALUES(138873767369,45514926115,1,8257338556929292758,3336784062560493244,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_etcd_learner_promotion','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873767369','2026-11-25T00:40:36Z','2026-11-25T00:55:50Z',914.0,'Run test_etcd_learner_promotion',15,1,'','','','','bdbeeb32b7f81078',NULL);
INSERT INTO "jobs" VALUES(138873768738,45514926115,1,8257338556929292758,5505640958385022528,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_join_with_custom_token_name','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873768738','2026-11-25T01:00:36Z','2026-11-25T01:16:20Z',944.0,'Run test_join_with_custom_token_name',15,1,'','','','','cbb87f101d781266',NULL);
INSERT INTO "jobs" VALUES(138873768740,45514926115,1,8257338556929292758,4509572574723864002,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_node_removal_during_concurrent_join','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873768740','2026-11-25T00:54:33Z','2026-11-25T01:10:01Z',928.0,'Run test_node_removal_during_concurrent_join',15,1,'','','','','8f26075cf61e6819',NULL);
INSERT INTO "jobs" VALUES(138873768769,45514926115,1,8257338556929292758,8208524497391909673,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_cert_refresh','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873768769','2026-11-25T01:02:54Z','2026-11-25T01:17:38Z',884.0,'Run test_cert_refresh',15,1,'','','','','1b353994352e5e1c',NULL);
INSERT INTO "jobs" VALUES(138873768816,45514926115,1,8257338556929292758,8531628513336458581,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_join_worker_with_duplicate_name_rejected','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873768816','2026-11-25T01:13:50Z','2026-11-25T01:29:57Z',967.0,'Run test_join_worker_with_duplicate_name_rejected',15,1,'','','','','8f9308537dc725f6',NULL);
INSERT INTO "jobs" VALUES(138873768840,45514926115,1,8257338556929292758,6964673204891189809,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_join_cp_with_duplicate_name_rejected','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873768840','2026-11-25T01:03:52Z','2026-11-25T01:20:24Z',992.0,'Run test_join_cp_with_duplicate_name_rejected',15,1,'','','','','85c475198318f337',NULL);
INSERT INTO "jobs" VALUES(138873769014,45514926115,1,8257338556929292758,8814948320143085239,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_clustering_race.py::test_wrong_token_race','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873769014','2026-11-25T01:15:36Z','2026-11-25T01:20:42Z',306.0,'Run test_wrong_token_race',15,1,'','','','','170c68613040961c',NULL);
INSERT INTO "jobs" VALUES(138873769060,45514926115,1,8257338556929292758,7785840330297230171,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_control_plane_taints.py::test_control_plane_taints','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873769060','2026-11-25T01:33:45Z','2026-11-25T01:37:50Z',245.0,'Run test_control_plane_taints',15,1,'','','','','3a64943759434bc6',NULL);
INSERT INTO "jobs" VALUES(138873769086,45514926115,1,8257338556929292758,2021453073612121776,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_config_propagation.py::test_config_propagation','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873769086','2026-11-25T01:18:21Z','2026-11-25T01:23:31Z',310.0,'Run test_config_propagation',15,1,'','','','','4de0d2421d8a2163',NULL);
INSERT INTO "jobs" VALUES(138873769122,45514926115,1,8257338556929292758,6241472316856987584,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_containerd.py::test_containerd','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873769122','2026-11-25T01:32:31Z','2026-11-25T01:46:43Z',852.0,'Run test_containerd',15,1,'','','','','e73dde44dd15cd9e',NULL);
INSERT INTO "jobs" VALUES(138873770605,45514926115,1,8257338556929292758,8098600479927501842,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_dns.py::test_dns','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873770605','2026-11-25T01:36:15Z','2026-11-25T01:50:47Z',872.0,'Run test_dns',15,1,'','','','','3d989ad5fdd1cd63',NULL);
INSERT INTO "jobs" VALUES(138873770634,45514926115,1,8257338556929292758,2710702283242608433,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_dns.py::test_dns_ha_rebalancing','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873770634','2026-11-25T01:47:17Z','2026-11-25T02:01:40Z',863.0,'Run test_dns_ha_rebalancing',15,1,'','','','','4965adefc632d5ea',NULL);
INSERT INTO "jobs" VALUES(138873770794,45514926115,1,8257338556929292758,4517989819913392630,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_dns.py::test_dns_cluster_dns_propagates_to_late_joiners','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873770794','2026-11-25T01:48:18Z','2026-11-25T02:04:46Z',988.0,'Run test_dns_cluster_dns_propagates_to_late_joiners',15,1,'','','','','3c977e4dae1d062b',NULL);
INSERT INTO "jobs" VALUES(138873770882,45514926115,1,8257338556929292758,5491939323726093949,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_external_certificates.py::test_vault_intermediate_ca','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873770882','2026-11-25T01:48:48Z','2026-11-25T01:54:22Z',334.0,'Run test_vault_intermediate_ca',15,1,'','','','','750c72b1432f00b1',NULL);
INSERT INTO "jobs" VALUES(138873770930,45514926115,1,8257338556929292758,8228492247415688296,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_external_certificates.py::test_partial_refresh','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873770930','2026-11-25T01:52:14Z','2026-11-25T01:57:16Z',302.0,'Run test_partial_refresh',15,1,'','','','','2ddc73e81db98d31',NULL);
INSERT INTO "jobs" VALUES(138873770964,45514926115,1,8257338556929292758,5996455134349631606,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_external_certificates.py::test_vault_certificates','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873770964','2026-11-25T01:52:13Z','2026-11-25T01:59:31Z',438.0,'Run test_vault_certificates',15,1,'','','','','7ccb62d90e0b2937',NULL);
INSERT INTO "jobs" VALUES(138873771016,45514926115,1,8257338556929292758,7503629074181835360,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_external_etcd.py::test_external_etcd','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873771016','2026-11-25T01:56:50Z','2026-11-25T02:31:05Z',2055.0,'Run test_external_etcd',15,1,'','','','','025f8f4cf9ef8622',NULL);
INSERT INTO "jobs" VALUES(138873771040,45514926115,1,8257338556929292758,6614933435947409318,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_fips_images.py::test_fips_images','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873771040','2026-11-25T02:06:05Z','2026-11-25T02:20:15Z',850.0,'Run test_fips_images',15,1,'','','','','95a428acf20c068b',NULL);
INSERT INTO "jobs" VALUES(138873771099,45514926115,1,8257338556929292758,7077401888159820349,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_feature_controller.py::test_feature_controller','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873771099','2026-11-25T02:02:02Z','2026-11-25T03:01:56Z',3594.0,'Run test_feature_controller',15,1,'','','','','7a4b63232208221d',NULL);
INSERT INTO "jobs" VALUES(138873771266,45514926115,1,8257338556929292758,1794786915324169134,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_gateway.py::test_gateway','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873771266','2026-11-25T02:10:27Z','2026-11-25T02:25:15Z',888.0,'Run test_gateway',15,1,'','','','','6c38f6786d8e8c0e',NULL);
INSERT INTO "jobs" VALUES(138873772296,45514926115,1,8257338556929292758,3005577891002492348,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_ingress.py::test_ingress','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873772296','2026-11-25T02:11:40Z','2026-11-25T02:25:30Z',830.0,'Run test_ingress',15,1,'','','','','7e48f01ec3fcb24a',NULL);
INSERT INTO "jobs" VALUES(138873772345,45514926115,1,8257338556929292758,3479370045047642975,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_ipv4','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873772345','2026-11-25T02:15:17Z','2026-11-25T02:40:05Z',1488.0,'Run test_loadbalancer_ipv4',15,1,'','','','','4bc5285287e6aeae',NULL);
INSERT INTO "jobs" VALUES(138873772369,45514926115,1,8257338556929292758,5754509363163597688,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_kubectl.py::test_kubectl','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873772369','2026-11-25T02:13:48Z','2026-11-25T02:28:23Z',875.0,'Run test_kubectl',15,1,'','','','','bd966e24408fb449',NULL);
INSERT INTO "jobs" VALUES(138873772609,45514926115,1,8257338556929292758,7783867012484795177,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_ipv6_dualstack','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873772609','2026-11-25T02:16:13Z','2026-11-25T02:40:23Z',1450.0,'Run test_loadbalancer_ipv6_dualstack',15,1,'','','','','fcc5baae93435446',NULL);
INSERT INTO "jobs" VALUES(138873772616,45514926115,1,8257338556929292758,1704408318753147925,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_bgp_single_peer','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873772616','2026-11-25T02:18:33Z','2026-11-25T02:42:25Z',1432.0,'Run test_loadbalancer_bgp_single_peer',15,1,'','','','','66c60ea44e81ccf8',NULL);
INSERT INTO "jobs" VALUES(138873772632,45514926115,1,8257338556929292758,4841900647150525261,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_ipv6_only','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873772632','2026-11-25T02:15:32Z','2026-11-25T02:39:36Z',1444.0,'Run test_loadbalancer_ipv6_only',15,1,'','','','','d216e170608d6e51',NULL);
INSERT INTO "jobs" VALUES(138873772778,45514926115,1,8257338556929292758,7244552992735704255,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_bgp_advertise_all_pools_annotation','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873772778','2026-11-25T02:34:29Z','2026-11-25T02:58:03Z',1414.0,'Run test_loadbalancer_bgp_advertise_all_pools_annotation',15,1,'','','','','f73f0cc1acb27f79',NULL);
INSERT INTO "jobs" VALUES(138873772806,45514926115,1,8257338556929292758,4528816879794418617,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_bgp_multi_peer_annotation','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873772806','2026-11-25T02:28:15Z','2026-11-25T02:52:58Z',1483.0,'Run test_loadbalancer_bgp_multi_peer_annotation',15,1,'','','','','35f73fbfa626fe68',NULL);
INSERT INTO "jobs" VALUES(138873772924,45514926115,1,8257338556929292758,6762723610637691384,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_bgp_annotation_peers_with_advertise_all_pools','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873772924','2026-11-25T02:34:57Z','2026-11-25T02:58:52Z',1435.0,'Run test_loadbalancer_bgp_annotation_peers_with_advertise_all_pools',15,1,'','','','','f3f4229ddd26290b',NULL);
INSERT INTO "jobs" VALUES(138873773065,45514926115,1,8257338556929292758,2039451668356319422,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_metrics_server.py::test_metrics_server','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873773065','2026-11-25T02:35:51Z','2026-11-25T02:49:56Z',845.0,'Run test_metrics_server',15,1,'','','','','0a66efd9a2002f65',NULL);
INSERT INTO "jobs" VALUES(138873774081,45514926115,1,8257338556929292758,2763647047582861381,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_network.py::test_network','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873774081','2026-11-25T02:37:43Z','2026-11-25T02:51:44Z',841.0,'Run test_network',15,1,'','','','','f2771e93e9d86af2',NULL);
INSERT INTO "jobs" VALUES(138873774220,45514926115,1,8257338556929292758,7429979914946985454,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_networking.py::test_jumbo','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873774220','2026-11-25T02:40:29Z','2026-11-25T02:55:55Z',926.0,'Run test_jumbo',15,1,'','','','','08c0bd527e13771e',NULL);
INSERT INTO "jobs" VALUES(138873774280,45514926115,1,8257338556929292758,2202346266234481281,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_networking.py::test_ipv6_only_on_dualstack_infra','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873774280','2026-11-25T02:40:09Z','2026-11-25T02:46:22Z',373.0,'Run test_ipv6_only_on_dualstack_infra',15,1,'','','','','62abb93c0ae8d7f7',NULL);
INSERT INTO "jobs" VALUES(138873774341,45514926115,1,8257338556929292758,2511144541952828183,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_networking.py::test_with_fan_networking','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873774341','2026-11-25T02:44:32Z','2026-11-25T03:02:15Z',1063.0,'Run test_with_fan_networking',15,1,'','','','','4db1fda263e61c48',NULL);
INSERT INTO "jobs" VALUES(138873774370,45514926115,1,8257338556929292758,7326153894705912225,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_networking.py::test_dual_nic','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873774370','2026-11-25T02:42:29Z','2026-11-25T02:57:15Z',886.0,'Run test_dual_nic',15,1,'','','','','6e8cb1c05407ad2f',NULL);
INSERT INTO "jobs" VALUES(138873774465,45514926115,1,8257338556929292758,5285235281532089170,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_node_availability_zone.py::test_node_availability_zone[True]','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873774465','2026-11-25T02:49:59Z','2026-11-25T03:05:25Z',926.0,'Run test_node_availability_zone[True]',15,1,'','','','','bb40ddc3376ea7c1',NULL);
INSERT INTO "jobs" VALUES(138873774561,45514926115,1,8257338556929292758,4558994298515762570,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_node_availability_zone.py::test_node_availability_zone[False]','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873774561','2026-11-25T02:46:27Z','2026-11-25T03:02:42Z',975.0,'Run test_node_availability_zone[False]',15,1,'','','','','bb40ddc3376ea7c1',NULL);
INSERT INTO "jobs" VALUES(138873774719,45514926115,1,8257338556929292758,456567319283042404,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_node_taints.py::test_node_taints','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873774719','2026-11-25T02:51:47Z','2026-11-25T03:06:37Z',890.0,'Run test_node_taints',15,1,'','','','','8be1893d8323d48e',NULL);
INSERT INTO "jobs" VALUES(138873775204,45514926115,1,8257338556929292758,7928141063688976800,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_smoke.py::test_smoke','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873775204','2026-11-25T02:53:04Z','2026-11-25T03:22:03Z',1739.0,'Run test_smoke',15,1,'','','','','dfeaf673308563b9',NULL);
INSERT INTO "jobs" VALUES(138873775835,45514926115,1,8257338556929292758,626283248852864754,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_snap_services.py::test_snap_services','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873775835','2026-11-25T02:55:59Z','2026-11-25T03:10:55Z',896.0,'Run test_snap_services',15,1,'','','','','57a5fae672fe669b',NULL);
INSERT INTO "jobs" VALUES(138873775909,45514926115,1,8257338556929292758,3875043291561368943,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_storage.py::test_storage','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873775909','2026-11-25T02:57:20Z','2026-11-25T03:11:48Z',868.0,'Run test_storage',15,1,'','','','','00b444820009a354',NULL);
INSERT INTO "jobs" VALUES(138873776118,45514926115,1,8257338556929292758,1502040164224341507,4665677964644239986,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873776118','2026-11-25T03:01:02Z','2026-11-25T03:42:01Z',2459.0,'Run test_version_upgrades',16,1,'','','','','d0f909e833a5044a',NULL);
INSERT INTO "jobs" VALUES(138873776133,45514926115,1,8257338556929292758,8818946055540338257,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_user_config.py::test_no_unnecessary_helm_revisions','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873776133','2026-11-25T02:58:56Z','2026-11-25T03:13:59Z',903.0,'Run test_no_unnecessary_helm_revisions',15,1,'','','','','c4dc8d585d42733f',NULL);
INSERT INTO "jobs" VALUES(138873776378,45514926115,1,8257338556929292758,5278883307534541841,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873776378','2026-11-25T03:02:19Z','2026-11-25T03:23:41Z',1282.0,'Run test_feature_upgrades_inplace',15,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(138873784906,45514926115,1,7011107965064077919,5946537373709334066,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_cleanup.py::test_containerd_base_dir_cli_flag','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873784906','2026-11-25T00:23:22Z','2026-11-25T00:44:35Z',1273.0,'Run test_containerd_base_dir_cli_flag',15,1,'','','','','493c2cab7d5d0deb',NULL);
INSERT INTO "jobs" VALUES(138873784914,45514926115,1,7011107965064077919,2193181179406752005,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_cleanup.py::test_node_cleanup','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873784914','2026-11-25T00:23:27Z','2026-11-25T00:51:18Z',1671.0,'Run test_node_cleanup',15,1,'','','','','e6a0fc63534194b6',NULL);
INSERT INTO "jobs" VALUES(138873784919,45514926115,1,7011107965064077919,4248028288569174769,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_airgapped.py::test_airgapped_with_proxy','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873784919','2026-11-25T00:23:19Z','2026-11-25T00:44:11Z',1252.0,'Run test_airgapped_with_proxy',15,1,'','','','','f1f7aa514e976fc3',NULL);
INSERT INTO "jobs" VALUES(138873784954,45514926115,1,7011107965064077919,4453464173578050782,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_annotations.py::test_no_remove','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873784954','2026-11-25T00:23:25Z','2026-11-25T00:52:01Z',1716.0,'Run test_no_remove',15,1,'','','','','f290de8f9597cab0',NULL);
INSERT INTO "jobs" VALUES(138873784978,45514926115,1,7011107965064077919,8089224025658792372,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_annotations.py::test_disable_separate_feature_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873784978','2026-11-25T00:23:28Z','2026-11-25T00:47:22Z',1434.0,'Run test_disable_separate_feature_upgrades',15,1,'','','','','bacb2e3f1e53eb91',NULL);
INSERT INTO "jobs" VALUES(138873785026,45514926115,1,7011107965064077919,3143124657961596182,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_disa_stig_clustering','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873785026','2026-11-25T00:52:21Z','2026-11-25T01:15:07Z',1366.0,'Run test_disa_stig_clustering',15,1,'','','','','d4bce8fad06b9fd4',NULL);
INSERT INTO "jobs" VALUES(138873785053,45514926115,1,7011107965064077919,7756166567012155725,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_node_join_succeeds_when_original_control_plane_is_down','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873785053','2026-11-25T00:57:31Z','2026-11-25T01:22:03Z',1472.0,'Run test_node_join_succeeds_when_original_control_plane_is_down',15,1,'','','','','aa6626357ef2c8c7',NULL);
INSERT INTO "jobs" VALUES(138873785059,45514926115,1,7011107965064077919,3336784062560493244,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_etcd_learner_promotion','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873785059','2026-11-25T00:46:19Z','2026-11-25T01:07:49Z',1290.0,'Run test_etcd_learner_promotion',15,1,'','','','','bdbeeb32b7f81078',NULL);
INSERT INTO "jobs" VALUES(138873785072,45514926115,1,7011107965064077919,6826525042822379381,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_concurrent_membership_restart_operations','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873785072','2026-11-25T00:57:06Z','2026-11-25T01:17:55Z',1249.0,'Run test_concurrent_membership_restart_operations',15,1,'','','','','e444e8bbba287346',NULL);
INSERT INTO "jobs" VALUES(138873785079,45514926115,1,7011107965064077919,4636070758974753331,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_mixed_concurrent_membership_operations','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873785079','2026-11-25T00:55:02Z','2026-11-25T01:19:25Z',1463.0,'Run test_mixed_concurrent_membership_operations',15,1,'','','','','0fd8ad952ddf64bc',NULL);
INSERT INTO "jobs" VALUES(138873785101,45514926115,1,7011107965064077919,1287304177846722168,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_annotations.py::test_skip_services_stop_on_remove','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873785101','2026-11-25T00:23:44Z','2026-11-25T00:45:05Z',1281.0,'Run test_skip_services_stop_on_remove',15,1,'','','','','fdb5b251e1d6cbc4',NULL);
INSERT INTO "jobs" VALUES(138873785108,45514926115,1,7011107965064077919,4550280296834891443,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_control_plane_nodes','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873785108','2026-11-25T00:43:43Z','2026-11-25T01:10:46Z',1623.0,'Run test_control_plane_nodes',15,1,'','','','','d49471bb9fa612d0',NULL);
INSERT INTO "jobs" VALUES(138873785124,45514926115,1,7011107965064077919,1412056433934365957,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_concurrent_worker_membership_operations','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873785124','2026-11-25T00:54:11Z','2026-11-25T01:19:58Z',1547.0,'Run test_concurrent_worker_membership_operations',15,1,'','','','','092cc8cd74024629',NULL);
INSERT INTO "jobs" VALUES(138873785126,45514926115,1,7011107965064077919,7068989555618619534,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_concurrent_cp_membership_operations','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873785126','2026-11-25T00:53:31Z','2026-11-25T01:18:35Z',1504.0,'Run test_concurrent_cp_membership_operations',15,1,'','','','','d48a71239753bf2b',NULL);
INSERT INTO "jobs" VALUES(138873785141,45514926115,1,7011107965064077919,1221268159672579857,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_airgapped.py::test_airgapped_with_image_mirror','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873785141','2026-11-25T00:23:40Z','2026-11-25T00:46:48Z',1388.0,'Run test_airgapped_with_image_mirror',15,1,'','','','','d5861ca66ee2d9b4',NULL);
INSERT INTO "jobs" VALUES(138873785153,45514926115,1,7011107965064077919,4826848027781065744,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_cleanup.py::test_node_cleanup_new_containerd_path','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873785153','2026-11-25T00:23:44Z','2026-11-25T00:35:01Z',677.0,'Run test_node_cleanup_new_containerd_path',15,1,'','','','','9cfe97983f3a5a69',NULL);
INSERT INTO "jobs" VALUES(138873785251,45514926115,1,7011107965064077919,8327346274532257147,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_worker_nodes','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873785251','2026-11-25T00:51:39Z','2026-11-25T01:13:49Z',1330.0,'Run test_worker_nodes',15,1,'','','','','f600814ee15ec650',NULL);
INSERT INTO "jobs" VALUES(138873786974,45514926115,1,7011107965064077919,4509572574723864002,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_node_removal_during_concurrent_join','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873786974','2026-11-25T00:58:22Z','2026-11-25T01:20:29Z',1327.0,'Run test_node_removal_during_concurrent_join',15,1,'','','','','8f26075cf61e6819',NULL);
INSERT INTO "jobs" VALUES(138873787027,45514926115,1,7011107965064077919,5505640958385022528,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_join_with_custom_token_name','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873787027','2026-11-25T01:22:53Z','2026-11-25T01:47:45Z',1492.0,'Run test_join_with_custom_token_name',15,1,'','','','','cbb87f101d781266',NULL);
INSERT INTO "jobs" VALUES(138873787141,45514926115,1,7011107965064077919,8208524497391909673,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_cert_refresh','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873787141','2026-11-25T01:36:14Z','2026-11-25T01:58:48Z',1354.0,'Run test_cert_refresh',15,1,'','','','','1b353994352e5e1c',NULL);
INSERT INTO "jobs" VALUES(138873787178,45514926115,1,7011107965064077919,6964673204891189809,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_join_cp_with_duplicate_name_rejected','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873787178','2026-11-25T01:43:50Z','2026-11-25T02:08:08Z',1458.0,'Run test_join_cp_with_duplicate_name_rejected',15,1,'','','','','85c475198318f337',NULL);
INSERT INTO "jobs" VALUES(138873787271,45514926115,1,7011107965064077919,8531628513336458581,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_clustering.py::test_join_worker_with_duplicate_name_rejected','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873787271','2026-11-25T01:45:32Z','2026-11-25T02:07:20Z',1308.0,'Run test_join_worker_with_duplicate_name_rejected',15,1,'','','','','8f9308537dc725f6',NULL);
INSERT INTO "jobs" VALUES(138873787346,45514926115,1,7011107965064077919,6241472316856987584,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_containerd.py::test_containerd','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873787346','2026-11-25T01:51:37Z','2026-11-25T02:10:15Z',1118.0,'Run test_containerd',15,1,'','','','','e73dde44dd15cd9e',NULL);
INSERT INTO "jobs" VALUES(138873787374,45514926115,1,7011107965064077919,2021453073612121776,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_config_propagation.py::test_config_propagation','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873787374','2026-11-25T01:51:10Z','2026-11-25T02:04:47Z',817.0,'Run test_config_propagation',15,1,'','','','','4de0d2421d8a2163',NULL);
INSERT INTO "jobs" VALUES(138873787446,45514926115,1,7011107965064077919,8814948320143085239,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_clustering_race.py::test_wrong_token_race','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873787446','2026-11-25T01:50:25Z','2026-11-25T02:14:31Z',1446.0,'Run test_wrong_token_race',15,1,'','','','','170c68613040961c',NULL);
INSERT INTO "jobs" VALUES(138873787702,45514926115,1,7011107965064077919,7785840330297230171,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_control_plane_taints.py::test_control_plane_taints','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873787702','2026-11-25T01:52:02Z','2026-11-25T02:00:39Z',517.0,'Run test_control_plane_taints',15,1,'','','','','3a64943759434bc6',NULL);
INSERT INTO "jobs" VALUES(138873789262,45514926115,1,7011107965064077919,4517989819913392630,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_dns.py::test_dns_cluster_dns_propagates_to_late_joiners','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873789262','2026-11-25T02:12:53Z','2026-11-25T02:38:23Z',1530.0,'Run test_dns_cluster_dns_propagates_to_late_joiners',15,1,'','','','','3c977e4dae1d062b',NULL);
INSERT INTO "jobs" VALUES(138873789289,45514926115,1,7011107965064077919,2710702283242608433,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_dns.py::test_dns_ha_rebalancing','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873789289','2026-11-25T02:10:44Z','2026-11-25T02:30:01Z',1157.0,'Run test_dns_ha_rebalancing',15,1,'','','','','4965adefc632d5ea',NULL);
INSERT INTO "jobs" VALUES(138873789301,45514926115,1,7011107965064077919,8098600479927501842,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_dns.py::test_dns','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873789301','2026-11-25T01:55:13Z','2026-11-25T02:13:19Z',1086.0,'Run test_dns',15,1,'','','','','3d989ad5fdd1cd63',NULL);
INSERT INTO "jobs" VALUES(138873789359,45514926115,1,7011107965064077919,5491939323726093949,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_external_certificates.py::test_vault_intermediate_ca','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873789359','2026-11-25T02:15:26Z','2026-11-25T02:38:33Z',1387.0,'Run test_vault_intermediate_ca',15,1,'','','','','750c72b1432f00b1',NULL);
INSERT INTO "jobs" VALUES(138873789441,45514926115,1,7011107965064077919,5996455134349631606,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_external_certificates.py::test_vault_certificates','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873789441','2026-11-25T02:15:40Z','2026-11-25T02:39:44Z',1444.0,'Run test_vault_certificates',15,1,'','','','','7ccb62d90e0b2937',NULL);
INSERT INTO "jobs" VALUES(138873789540,45514926115,1,7011107965064077919,7503629074181835360,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_external_etcd.py::test_external_etcd','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873789540','2026-11-25T02:20:17Z','2026-11-25T03:00:09Z',2392.0,'Run test_external_etcd',15,1,'','','','','025f8f4cf9ef8622',NULL);
INSERT INTO "jobs" VALUES(138873789556,45514926115,1,7011107965064077919,8228492247415688296,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_external_certificates.py::test_partial_refresh','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873789556','2026-11-25T02:18:37Z','2026-11-25T02:29:48Z',671.0,'Run test_partial_refresh',15,1,'','','','','2ddc73e81db98d31',NULL);
INSERT INTO "jobs" VALUES(138873789687,45514926115,1,7011107965064077919,7077401888159820349,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_feature_controller.py::test_feature_controller','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873789687','2026-11-25T02:20:54Z','2026-11-25T03:25:42Z',3888.0,'Run test_feature_controller',15,1,'','','','','7a4b63232208221d',NULL);
INSERT INTO "jobs" VALUES(138873790142,45514926115,1,7011107965064077919,6614933435947409318,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_fips_images.py::test_fips_images','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873790142','2026-11-25T02:22:47Z','2026-11-25T02:40:38Z',1071.0,'Run test_fips_images',15,1,'','','','','95a428acf20c068b',NULL);
INSERT INTO "jobs" VALUES(138873790200,45514926115,1,7011107965064077919,1794786915324169134,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_gateway.py::test_gateway','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873790200','2026-11-25T02:23:54Z','2026-11-25T02:43:09Z',1155.0,'Run test_gateway',15,1,'','','','','6c38f6786d8e8c0e',NULL);
INSERT INTO "jobs" VALUES(138873791298,45514926115,1,7011107965064077919,3005577891002492348,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_ingress.py::test_ingress','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873791298','2026-11-25T02:24:47Z','2026-11-25T02:45:02Z',1215.0,'Run test_ingress',15,1,'','','','','7e48f01ec3fcb24a',NULL);
INSERT INTO "jobs" VALUES(138873791434,45514926115,1,7011107965064077919,3479370045047642975,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_ipv4','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873791434','2026-11-25T02:36:37Z','2026-11-25T03:07:18Z',1841.0,'Run test_loadbalancer_ipv4',15,1,'','','','','4bc5285287e6aeae',NULL);
INSERT INTO "jobs" VALUES(138873791462,45514926115,1,7011107965064077919,4841900647150525261,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_ipv6_only','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873791462','2026-11-25T02:39:31Z','2026-11-25T03:10:27Z',1856.0,'Run test_loadbalancer_ipv6_only',15,1,'','','','','d216e170608d6e51',NULL);
INSERT INTO "jobs" VALUES(138873791549,45514926115,1,7011107965064077919,5754509363163597688,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_kubectl.py::test_kubectl','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873791549','2026-11-25T02:36:12Z','2026-11-25T02:56:03Z',1191.0,'Run test_kubectl',15,1,'','','','','bd966e24408fb449',NULL);
INSERT INTO "jobs" VALUES(138873791672,45514926115,1,7011107965064077919,4528816879794418617,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_bgp_multi_peer_annotation','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873791672','2026-11-25T02:40:40Z','2026-11-25T03:08:19Z',1659.0,'Run test_loadbalancer_bgp_multi_peer_annotation',15,1,'','','','','35f73fbfa626fe68',NULL);
INSERT INTO "jobs" VALUES(138873791714,45514926115,1,7011107965064077919,7783867012484795177,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_ipv6_dualstack','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873791714','2026-11-25T02:39:35Z','2026-11-25T03:08:49Z',1754.0,'Run test_loadbalancer_ipv6_dualstack',15,1,'','','','','fcc5baae93435446',NULL);
INSERT INTO "jobs" VALUES(138873791773,45514926115,1,7011107965064077919,1704408318753147925,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_bgp_single_peer','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873791773','2026-11-25T02:39:46Z','2026-11-25T03:08:06Z',1700.0,'Run test_loadbalancer_bgp_single_peer',15,1,'','','','','66c60ea44e81ccf8',NULL);
INSERT INTO "jobs" VALUES(138873792401,45514926115,1,7011107965064077919,6762723610637691384,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_bgp_annotation_peers_with_advertise_all_pools','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873792401','2026-11-25T02:45:04Z','2026-11-25T03:14:30Z',1766.0,'Run test_loadbalancer_bgp_annotation_peers_with_advertise_all_pools',15,1,'','','','','f3f4229ddd26290b',NULL);
INSERT INTO "jobs" VALUES(138873792409,45514926115,1,7011107965064077919,7244552992735704255,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_bgp_advertise_all_pools_annotation','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873792409','2026-11-25T02:43:11Z','2026-11-25T03:11:48Z',1717.0,'Run test_loadbalancer_bgp_advertise_all_pools_annotation',15,1,'','','','','f73f0cc1acb27f79',NULL);
INSERT INTO "jobs" VALUES(138873792601,45514926115,1,7011107965064077919,2039451668356319422,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_metrics_server.py::test_metrics_server','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873792601','2026-11-25T02:56:04Z','2026-11-25T03:16:16Z',1212.0,'Run test_metrics_server',15,1,'','','','','0a66efd9a2002f65',NULL);
INSERT INTO "jobs" VALUES(138873793476,45514926115,1,7011107965064077919,2763647047582861381,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_network.py::test_network','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873793476','2026-11-25T03:00:10Z','2026-11-25T03:22:59Z',1369.0,'Run test_network',15,1,'','','','','f2771e93e9d86af2',NULL);
INSERT INTO "jobs" VALUES(138873793733,45514926115,1,7011107965064077919,7326153894705912225,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_networking.py::test_dual_nic','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873793733','2026-11-25T03:08:51Z','2026-11-25T03:30:26Z',1295.0,'Run test_dual_nic',15,1,'','','','','6e8cb1c05407ad2f',NULL);
INSERT INTO "jobs" VALUES(138873793739,45514926115,1,7011107965064077919,2202346266234481281,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_networking.py::test_ipv6_only_on_dualstack_infra','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873793739','2026-11-25T03:08:07Z','2026-11-25T03:35:58Z',1671.0,'Run test_ipv6_only_on_dualstack_infra',15,1,'','','','','62abb93c0ae8d7f7',NULL);
INSERT INTO "jobs" VALUES(138873793785,45514926115,1,7011107965064077919,7429979914946985454,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_networking.py::test_jumbo','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873793785','2026-11-25T03:08:20Z','2026-11-25T03:29:30Z',1270.0,'Run test_jumbo',15,1,'','','','','08c0bd527e13771e',NULL);
INSERT INTO "jobs" VALUES(138873794077,45514926115,1,7011107965064077919,4558994298515762570,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_node_availability_zone.py::test_node_availability_zone[False]','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873794077','2026-11-25T03:11:50Z','2026-11-25T03:33:12Z',1282.0,'Run test_node_availability_zone[False]',15,1,'','','','','bb40ddc3376ea7c1',NULL);
INSERT INTO "jobs" VALUES(138873794082,45514926115,1,7011107965064077919,2511144541952828183,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_networking.py::test_with_fan_networking','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873794082','2026-11-25T03:10:29Z','2026-11-25T03:32:33Z',1324.0,'Run test_with_fan_networking',15,1,'','','','','4db1fda263e61c48',NULL);
INSERT INTO "jobs" VALUES(138873794516,45514926115,1,7011107965064077919,5285235281532089170,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_node_availability_zone.py::test_node_availability_zone[True]','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873794516','2026-11-25T03:14:33Z','2026-11-25T03:34:30Z',1197.0,'Run test_node_availability_zone[True]',15,1,'','','','','bb40ddc3376ea7c1',NULL);
INSERT INTO "jobs" VALUES(138873794665,45514926115,1,7011107965064077919,456567319283042404,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_node_taints.py::test_node_taints','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873794665','2026-11-25T03:16:18Z','2026-11-25T03:38:58Z',1360.0,'Run test_node_taints',15,1,'','','','','8be1893d8323d48e',NULL);
INSERT INTO "jobs" VALUES(138873794719,45514926115,1,7011107965064077919,7928141063688976800,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_smoke.py::test_smoke','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873794719','2026-11-25T03:16:57Z','2026-11-25T03:50:50Z',2033.0,'Run test_smoke',15,1,'','','','','dfeaf673308563b9',NULL);
INSERT INTO "jobs" VALUES(138873795655,45514926115,1,7011107965064077919,626283248852864754,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_snap_services.py::test_snap_services','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873795655','2026-11-25T03:23:01Z','2026-11-25T03:44:16Z',1275.0,'Run test_snap_services',15,1,'','','','','57a5fae672fe669b',NULL);
INSERT INTO "jobs" VALUES(138873795888,45514926115,1,7011107965064077919,3875043291561368943,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_storage.py::test_storage','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873795888','2026-11-25T03:25:44Z','2026-11-25T03:44:57Z',1153.0,'Run test_storage',15,1,'','','','','00b444820009a354',NULL);
INSERT INTO "jobs" VALUES(138873796262,45514926115,1,7011107965064077919,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873796262','2026-11-25T03:32:35Z','2026-11-25T04:14:52Z',2537.0,'Run test_version_upgrades',16,1,'','','','','c91aba6f97aa36b1',NULL);
INSERT INTO "jobs" VALUES(138873796267,45514926115,1,7011107965064077919,8818946055540338257,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_user_config.py::test_no_unnecessary_helm_revisions','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873796267','2026-11-25T03:30:28Z','2026-11-25T03:48:54Z',1106.0,'Run test_no_unnecessary_helm_revisions',15,1,'','','','','c4dc8d585d42733f',NULL);
INSERT INTO "jobs" VALUES(138873796384,45514926115,1,7011107965064077919,5278883307534541841,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873796384','2026-11-25T03:34:32Z','2026-11-25T04:09:07Z',2075.0,'Run test_feature_upgrades_inplace',15,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(138873854138,45514926115,1,3585026357146120001,5502629962786338651,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.37-classic/edge) / tests/test_user_config.py::test_user_config','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138873854138','2026-11-25T02:37:17Z','2026-11-25T02:40:50Z',213.0,'Run test_user_config',15,1,'','','','','67e65089337e0c18',NULL);
INSERT INTO "jobs" VALUES(138874012090,45514926115,1,8021238233161230949,8327346274532257147,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_worker_nodes','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874012090','2026-11-25T00:45:16Z','2026-11-25T01:03:58Z',1122.0,'Run test_worker_nodes',15,1,'','','','','f600814ee15ec650',NULL);
INSERT INTO "jobs" VALUES(138874012107,45514926115,1,8021238233161230949,7756166567012155725,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_node_join_succeeds_when_original_control_plane_is_down','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874012107','2026-11-25T00:56:20Z','2026-11-25T01:16:04Z',1184.0,'Run test_node_join_succeeds_when_original_control_plane_is_down',15,1,'','','','','aa6626357ef2c8c7',NULL);
INSERT INTO "jobs" VALUES(138874012123,45514926115,1,8021238233161230949,4248028288569174769,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_airgapped.py::test_airgapped_with_proxy','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874012123','2026-11-25T00:26:40Z','2026-11-25T00:44:41Z',1081.0,'Run test_airgapped_with_proxy',15,1,'','','','','f1f7aa514e976fc3',NULL);
INSERT INTO "jobs" VALUES(138874012133,45514926115,1,8021238233161230949,2193181179406752005,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_cleanup.py::test_node_cleanup','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874012133','2026-11-25T00:26:40Z','2026-11-25T00:51:39Z',1499.0,'Run test_node_cleanup',15,1,'','','','','e6a0fc63534194b6',NULL);
INSERT INTO "jobs" VALUES(138874012135,45514926115,1,8021238233161230949,4826848027781065744,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_cleanup.py::test_node_cleanup_new_containerd_path','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874012135','2026-11-25T00:26:35Z','2026-11-25T00:33:24Z',409.0,'Run test_node_cleanup_new_containerd_path',15,1,'','','','','9cfe97983f3a5a69',NULL);
INSERT INTO "jobs" VALUES(138874012172,45514926115,1,8021238233161230949,1287304177846722168,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_annotations.py::test_skip_services_stop_on_remove','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874012172','2026-11-25T00:26:44Z','2026-11-25T00:44:17Z',1053.0,'Run test_skip_services_stop_on_remove',15,1,'','','','','fdb5b251e1d6cbc4',NULL);
INSERT INTO "jobs" VALUES(138874012174,45514926115,1,8021238233161230949,3336784062560493244,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_etcd_learner_promotion','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874012174','2026-11-25T00:44:39Z','2026-11-25T01:01:34Z',1015.0,'Run test_etcd_learner_promotion',15,1,'','','','','bdbeeb32b7f81078',NULL);
INSERT INTO "jobs" VALUES(138874012190,45514926115,1,8021238233161230949,4636070758974753331,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_mixed_concurrent_membership_operations','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874012190','2026-11-25T00:53:37Z','2026-11-25T01:12:11Z',1114.0,'Run test_mixed_concurrent_membership_operations',15,1,'','','','','0fd8ad952ddf64bc',NULL);
INSERT INTO "jobs" VALUES(138874012199,45514926115,1,8021238233161230949,4550280296834891443,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_control_plane_nodes','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874012199','2026-11-25T00:44:10Z','2026-11-25T01:04:36Z',1226.0,'Run test_control_plane_nodes',15,1,'','','','','d49471bb9fa612d0',NULL);
INSERT INTO "jobs" VALUES(138874012204,45514926115,1,8021238233161230949,7068989555618619534,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_concurrent_cp_membership_operations','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874012204','2026-11-25T00:51:59Z','2026-11-25T01:11:15Z',1156.0,'Run test_concurrent_cp_membership_operations',15,1,'','','','','d48a71239753bf2b',NULL);
INSERT INTO "jobs" VALUES(138874012233,45514926115,1,8021238233161230949,4453464173578050782,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_annotations.py::test_no_remove','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874012233','2026-11-25T00:26:45Z','2026-11-25T00:35:19Z',514.0,'Run test_no_remove',15,1,'','','','','f290de8f9597cab0',NULL);
INSERT INTO "jobs" VALUES(138874012246,45514926115,1,8021238233161230949,1221268159672579857,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_airgapped.py::test_airgapped_with_image_mirror','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874012246','2026-11-25T00:26:42Z','2026-11-25T00:48:12Z',1290.0,'Run test_airgapped_with_image_mirror',15,1,'','','','','d5861ca66ee2d9b4',NULL);
INSERT INTO "jobs" VALUES(138874012253,45514926115,1,8021238233161230949,8089224025658792372,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_annotations.py::test_disable_separate_feature_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874012253','2026-11-25T00:26:53Z','2026-11-25T00:45:16Z',1103.0,'Run test_disable_separate_feature_upgrades',15,1,'','','','','bacb2e3f1e53eb91',NULL);
INSERT INTO "jobs" VALUES(138874012273,45514926115,1,8021238233161230949,5946537373709334066,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_cleanup.py::test_containerd_base_dir_cli_flag','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874012273','2026-11-25T00:26:53Z','2026-11-25T00:33:40Z',407.0,'Run test_containerd_base_dir_cli_flag',15,1,'','','','','493c2cab7d5d0deb',NULL);
INSERT INTO "jobs" VALUES(138874012281,45514926115,1,8021238233161230949,1412056433934365957,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_concurrent_worker_membership_operations','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874012281','2026-11-25T00:52:37Z','2026-11-25T01:11:00Z',1103.0,'Run test_concurrent_worker_membership_operations',15,1,'','','','','092cc8cd74024629',NULL);
INSERT INTO "jobs" VALUES(138874012357,45514926115,1,8021238233161230949,3143124657961596182,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_disa_stig_clustering','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874012357','2026-11-25T00:46:28Z','2026-11-25T01:05:15Z',1127.0,'Run test_disa_stig_clustering',15,1,'','','','','d4bce8fad06b9fd4',NULL);
INSERT INTO "jobs" VALUES(138874012363,45514926115,1,8021238233161230949,6826525042822379381,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_concurrent_membership_restart_operations','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874012363','2026-11-25T00:55:48Z','2026-11-25T01:13:13Z',1045.0,'Run test_concurrent_membership_restart_operations',15,1,'','','','','e444e8bbba287346',NULL);
INSERT INTO "jobs" VALUES(138874014279,45514926115,1,8021238233161230949,4509572574723864002,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_node_removal_during_concurrent_join','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874014279','2026-11-25T00:57:22Z','2026-11-25T01:15:48Z',1106.0,'Run test_node_removal_during_concurrent_join',15,1,'','','','','8f26075cf61e6819',NULL);
INSERT INTO "jobs" VALUES(138874014318,45514926115,1,8021238233161230949,6964673204891189809,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_join_cp_with_duplicate_name_rejected','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874014318','2026-11-25T01:18:32Z','2026-11-25T01:37:14Z',1122.0,'Run test_join_cp_with_duplicate_name_rejected',15,1,'','','','','85c475198318f337',NULL);
INSERT INTO "jobs" VALUES(138874014390,45514926115,1,8021238233161230949,2021453073612121776,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_config_propagation.py::test_config_propagation','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874014390','2026-11-25T01:40:59Z','2026-11-25T01:49:28Z',509.0,'Run test_config_propagation',15,1,'','','','','4de0d2421d8a2163',NULL);
INSERT INTO "jobs" VALUES(138874014403,45514926115,1,8021238233161230949,8531628513336458581,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_join_worker_with_duplicate_name_rejected','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874014403','2026-11-25T01:19:48Z','2026-11-25T01:36:38Z',1010.0,'Run test_join_worker_with_duplicate_name_rejected',15,1,'','','','','8f9308537dc725f6',NULL);
INSERT INTO "jobs" VALUES(138874014470,45514926115,1,8021238233161230949,8208524497391909673,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_cert_refresh','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874014470','2026-11-25T01:15:36Z','2026-11-25T01:32:47Z',1031.0,'Run test_cert_refresh',15,1,'','','','','1b353994352e5e1c',NULL);
INSERT INTO "jobs" VALUES(138874014523,45514926115,1,8021238233161230949,5505640958385022528,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_join_with_custom_token_name','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874014523','2026-11-25T01:10:27Z','2026-11-25T01:29:01Z',1114.0,'Run test_join_with_custom_token_name',15,1,'','','','','cbb87f101d781266',NULL);
INSERT INTO "jobs" VALUES(138874014612,45514926115,1,8021238233161230949,6241472316856987584,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_containerd.py::test_containerd','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874014612','2026-11-25T01:43:09Z','2026-11-25T01:58:33Z',924.0,'Run test_containerd',15,1,'','','','','e73dde44dd15cd9e',NULL);
INSERT INTO "jobs" VALUES(138874014630,45514926115,1,8021238233161230949,8814948320143085239,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_clustering_race.py::test_wrong_token_race','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874014630','2026-11-25T01:37:03Z','2026-11-25T01:46:41Z',578.0,'Run test_wrong_token_race',15,1,'','','','','170c68613040961c',NULL);
INSERT INTO "jobs" VALUES(138874014897,45514926115,1,8021238233161230949,7785840330297230171,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_control_plane_taints.py::test_control_plane_taints','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874014897','2026-11-25T01:46:15Z','2026-11-25T01:51:46Z',331.0,'Run test_control_plane_taints',15,1,'','','','','3a64943759434bc6',NULL);
INSERT INTO "jobs" VALUES(138874016295,45514926115,1,8021238233161230949,8098600479927501842,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_dns.py::test_dns','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874016295','2026-11-25T01:46:54Z','2026-11-25T02:02:36Z',942.0,'Run test_dns',15,1,'','','','','3d989ad5fdd1cd63',NULL);
INSERT INTO "jobs" VALUES(138874016347,45514926115,1,8021238233161230949,4517989819913392630,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_dns.py::test_dns_cluster_dns_propagates_to_late_joiners','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874016347','2026-11-25T02:04:18Z','2026-11-25T02:24:05Z',1187.0,'Run test_dns_cluster_dns_propagates_to_late_joiners',15,1,'','','','','3c977e4dae1d062b',NULL);
INSERT INTO "jobs" VALUES(138874016473,45514926115,1,8021238233161230949,2710702283242608433,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_dns.py::test_dns_ha_rebalancing','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874016473','2026-11-25T02:01:42Z','2026-11-25T02:18:24Z',1002.0,'Run test_dns_ha_rebalancing',15,1,'','','','','4965adefc632d5ea',NULL);
INSERT INTO "jobs" VALUES(138874016697,45514926115,1,8021238233161230949,5491939323726093949,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_external_certificates.py::test_vault_intermediate_ca','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874016697','2026-11-25T02:05:41Z','2026-11-25T02:14:10Z',509.0,'Run test_vault_intermediate_ca',15,1,'','','','','750c72b1432f00b1',NULL);
INSERT INTO "jobs" VALUES(138874016737,45514926115,1,8021238233161230949,5996455134349631606,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_external_certificates.py::test_vault_certificates','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874016737','2026-11-25T02:05:54Z','2026-11-25T02:14:13Z',499.0,'Run test_vault_certificates',15,1,'','','','','7ccb62d90e0b2937',NULL);
INSERT INTO "jobs" VALUES(138874016773,45514926115,1,8021238233161230949,8228492247415688296,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_external_certificates.py::test_partial_refresh','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874016773','2026-11-25T02:05:59Z','2026-11-25T02:12:57Z',418.0,'Run test_partial_refresh',15,1,'','','','','2ddc73e81db98d31',NULL);
INSERT INTO "jobs" VALUES(138874016793,45514926115,1,8021238233161230949,7077401888159820349,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_feature_controller.py::test_feature_controller','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874016793','2026-11-25T02:11:30Z','2026-11-25T03:13:00Z',3690.0,'Run test_feature_controller',15,1,'','','','','7a4b63232208221d',NULL);
INSERT INTO "jobs" VALUES(138874016982,45514926115,1,8021238233161230949,7503629074181835360,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_external_etcd.py::test_external_etcd','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874016982','2026-11-25T02:10:21Z','2026-11-25T02:46:51Z',2190.0,'Run test_external_etcd',15,1,'','','','','025f8f4cf9ef8622',NULL);
INSERT INTO "jobs" VALUES(138874017016,45514926115,1,8021238233161230949,6614933435947409318,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_fips_images.py::test_fips_images','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874017016','2026-11-25T02:11:59Z','2026-11-25T02:28:34Z',995.0,'Run test_fips_images',15,1,'','','','','95a428acf20c068b',NULL);
INSERT INTO "jobs" VALUES(138874017393,45514926115,1,8021238233161230949,1794786915324169134,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_gateway.py::test_gateway','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874017393','2026-11-25T02:12:45Z','2026-11-25T02:28:30Z',945.0,'Run test_gateway',15,1,'','','','','6c38f6786d8e8c0e',NULL);
INSERT INTO "jobs" VALUES(138874018798,45514926115,1,8021238233161230949,3005577891002492348,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_ingress.py::test_ingress','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874018798','2026-11-25T02:16:30Z','2026-11-25T02:31:55Z',925.0,'Run test_ingress',15,1,'','','','','7e48f01ec3fcb24a',NULL);
INSERT INTO "jobs" VALUES(138874019004,45514926115,1,8021238233161230949,5754509363163597688,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_kubectl.py::test_kubectl','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874019004','2026-11-25T02:23:29Z','2026-11-25T02:41:26Z',1077.0,'Run test_kubectl',15,1,'','','','','bd966e24408fb449',NULL);
INSERT INTO "jobs" VALUES(138874019071,45514926115,1,8021238233161230949,3479370045047642975,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_ipv4','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874019071','2026-11-25T02:23:35Z','2026-11-25T02:50:54Z',1639.0,'Run test_loadbalancer_ipv4',15,1,'','','','','4bc5285287e6aeae',NULL);
INSERT INTO "jobs" VALUES(138874019272,45514926115,1,8021238233161230949,7783867012484795177,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_ipv6_dualstack','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874019272','2026-11-25T02:27:00Z','2026-11-25T02:53:25Z',1585.0,'Run test_loadbalancer_ipv6_dualstack',15,1,'','','','','fcc5baae93435446',NULL);
INSERT INTO "jobs" VALUES(138874019376,45514926115,1,8021238233161230949,1704408318753147925,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_bgp_single_peer','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874019376','2026-11-25T02:32:51Z','2026-11-25T02:57:28Z',1477.0,'Run test_loadbalancer_bgp_single_peer',15,1,'','','','','66c60ea44e81ccf8',NULL);
INSERT INTO "jobs" VALUES(138874019384,45514926115,1,8021238233161230949,4841900647150525261,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_ipv6_only','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874019384','2026-11-25T02:23:42Z','2026-11-25T02:51:17Z',1655.0,'Run test_loadbalancer_ipv6_only',15,1,'','','','','d216e170608d6e51',NULL);
INSERT INTO "jobs" VALUES(138874019440,45514926115,1,8021238233161230949,4528816879794418617,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_bgp_multi_peer_annotation','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874019440','2026-11-25T02:35:51Z','2026-11-25T03:01:16Z',1525.0,'Run test_loadbalancer_bgp_multi_peer_annotation',15,1,'','','','','35f73fbfa626fe68',NULL);
INSERT INTO "jobs" VALUES(138874019474,45514926115,1,8021238233161230949,7244552992735704255,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_bgp_advertise_all_pools_annotation','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874019474','2026-11-25T02:35:57Z','2026-11-25T03:01:01Z',1504.0,'Run test_loadbalancer_bgp_advertise_all_pools_annotation',15,1,'','','','','f73f0cc1acb27f79',NULL);
INSERT INTO "jobs" VALUES(138874019868,45514926115,1,8021238233161230949,6762723610637691384,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_bgp_annotation_peers_with_advertise_all_pools','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874019868','2026-11-25T02:37:52Z','2026-11-25T03:03:16Z',1524.0,'Run test_loadbalancer_bgp_annotation_peers_with_advertise_all_pools',15,1,'','','','','f3f4229ddd26290b',NULL);
INSERT INTO "jobs" VALUES(138874019926,45514926115,1,8021238233161230949,2039451668356319422,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_metrics_server.py::test_metrics_server','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874019926','2026-11-25T02:41:31Z','2026-11-25T02:57:26Z',955.0,'Run test_metrics_server',15,1,'','','','','0a66efd9a2002f65',NULL);
INSERT INTO "jobs" VALUES(138874021011,45514926115,1,8021238233161230949,2763647047582861381,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_network.py::test_network','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874021011','2026-11-25T02:46:55Z','2026-11-25T03:02:21Z',926.0,'Run test_network',15,1,'','','','','f2771e93e9d86af2',NULL);
INSERT INTO "jobs" VALUES(138874021394,45514926115,1,8021238233161230949,2202346266234481281,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_networking.py::test_ipv6_only_on_dualstack_infra','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874021394','2026-11-25T02:51:21Z','2026-11-25T02:59:04Z',463.0,'Run test_ipv6_only_on_dualstack_infra',15,1,'','','','','62abb93c0ae8d7f7',NULL);
INSERT INTO "jobs" VALUES(138874021548,45514926115,1,8021238233161230949,7429979914946985454,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_networking.py::test_jumbo','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874021548','2026-11-25T02:53:29Z','2026-11-25T03:11:17Z',1068.0,'Run test_jumbo',15,1,'','','','','08c0bd527e13771e',NULL);
INSERT INTO "jobs" VALUES(138874021699,45514926115,1,8021238233161230949,4558994298515762570,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_node_availability_zone.py::test_node_availability_zone[False]','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874021699','2026-11-25T02:57:32Z','2026-11-25T03:16:53Z',1161.0,'Run test_node_availability_zone[False]',15,1,'','','','','bb40ddc3376ea7c1',NULL);
INSERT INTO "jobs" VALUES(138874021737,45514926115,1,8021238233161230949,7326153894705912225,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_networking.py::test_dual_nic','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874021737','2026-11-25T02:55:55Z','2026-11-25T03:13:34Z',1059.0,'Run test_dual_nic',15,1,'','','','','6e8cb1c05407ad2f',NULL);
INSERT INTO "jobs" VALUES(138874021776,45514926115,1,8021238233161230949,2511144541952828183,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_networking.py::test_with_fan_networking','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874021776','2026-11-25T02:57:31Z','2026-11-25T03:14:50Z',1039.0,'Run test_with_fan_networking',15,1,'','','','','4db1fda263e61c48',NULL);
INSERT INTO "jobs" VALUES(138874021996,45514926115,1,8021238233161230949,5285235281532089170,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_node_availability_zone.py::test_node_availability_zone[True]','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874021996','2026-11-25T02:59:08Z','2026-11-25T03:17:23Z',1095.0,'Run test_node_availability_zone[True]',15,1,'','','','','bb40ddc3376ea7c1',NULL);
INSERT INTO "jobs" VALUES(138874022112,45514926115,1,8021238233161230949,456567319283042404,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_node_taints.py::test_node_taints','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874022112','2026-11-25T03:01:05Z','2026-11-25T03:18:27Z',1042.0,'Run test_node_taints',15,1,'','','','','8be1893d8323d48e',NULL);
INSERT INTO "jobs" VALUES(138874022302,45514926115,1,8021238233161230949,7928141063688976800,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_smoke.py::test_smoke','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874022302','2026-11-25T03:01:19Z','2026-11-25T03:31:10Z',1791.0,'Run test_smoke',15,1,'','','','','dfeaf673308563b9',NULL);
INSERT INTO "jobs" VALUES(138874023169,45514926115,1,8021238233161230949,626283248852864754,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_snap_services.py::test_snap_services','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874023169','2026-11-25T03:02:25Z','2026-11-25T03:19:38Z',1033.0,'Run test_snap_services',15,1,'','','','','57a5fae672fe669b',NULL);
INSERT INTO "jobs" VALUES(138874023260,45514926115,1,8021238233161230949,3875043291561368943,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_storage.py::test_storage','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874023260','2026-11-25T03:03:20Z','2026-11-25T03:19:18Z',958.0,'Run test_storage',15,1,'','','','','00b444820009a354',NULL);
INSERT INTO "jobs" VALUES(138874023732,45514926115,1,8021238233161230949,1502040164224341507,4665677964644239986,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874023732','2026-11-25T03:13:35Z','2026-11-25T04:02:21Z',2926.0,'Run test_version_upgrades',16,1,'','','','','d0f909e833a5044a',NULL);
INSERT INTO "jobs" VALUES(138874023831,45514926115,1,8021238233161230949,8818946055540338257,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_user_config.py::test_no_unnecessary_helm_revisions','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874023831','2026-11-25T03:13:04Z','2026-11-25T03:28:50Z',946.0,'Run test_no_unnecessary_helm_revisions',15,1,'','','','','c4dc8d585d42733f',NULL);
INSERT INTO "jobs" VALUES(138874024011,45514926115,1,8021238233161230949,5278883307534541841,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874024011','2026-11-25T03:16:07Z','2026-11-25T03:42:06Z',1559.0,'Run test_feature_upgrades_inplace',15,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(138874056133,45514926115,1,5272601827007986976,8089224025658792372,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_annotations.py::test_disable_separate_feature_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874056133','2026-11-25T00:27:09Z','2026-11-25T00:44:25Z',1036.0,'Run test_disable_separate_feature_upgrades',15,1,'','','','','bacb2e3f1e53eb91',NULL);
INSERT INTO "jobs" VALUES(138874056136,45514926115,1,5272601827007986976,5946537373709334066,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_cleanup.py::test_containerd_base_dir_cli_flag','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874056136','2026-11-25T00:27:32Z','2026-11-25T00:32:58Z',326.0,'Run test_containerd_base_dir_cli_flag',15,1,'','','','','493c2cab7d5d0deb',NULL);
INSERT INTO "jobs" VALUES(138874056137,45514926115,1,5272601827007986976,4550280296834891443,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_control_plane_nodes','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874056137','2026-11-25T00:43:14Z','2026-11-25T01:00:45Z',1051.0,'Run test_control_plane_nodes',15,1,'','','','','d49471bb9fa612d0',NULL);
INSERT INTO "jobs" VALUES(138874056143,45514926115,1,5272601827007986976,4636070758974753331,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_mixed_concurrent_membership_operations','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874056143','2026-11-25T00:52:03Z','2026-11-25T01:07:23Z',920.0,'Run test_mixed_concurrent_membership_operations',15,1,'','','','','0fd8ad952ddf64bc',NULL);
INSERT INTO "jobs" VALUES(138874056149,45514926115,1,5272601827007986976,1412056433934365957,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_concurrent_worker_membership_operations','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874056149','2026-11-25T00:50:24Z','2026-11-25T01:05:37Z',913.0,'Run test_concurrent_worker_membership_operations',15,1,'','','','','092cc8cd74024629',NULL);
INSERT INTO "jobs" VALUES(138874056150,45514926115,1,5272601827007986976,1221268159672579857,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_airgapped.py::test_airgapped_with_image_mirror','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874056150','2026-11-25T00:27:22Z','2026-11-25T00:44:52Z',1050.0,'Run test_airgapped_with_image_mirror',15,1,'','','','','d5861ca66ee2d9b4',NULL);
INSERT INTO "jobs" VALUES(138874056156,45514926115,1,5272601827007986976,4453464173578050782,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_annotations.py::test_no_remove','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874056156','2026-11-25T00:27:25Z','2026-11-25T00:33:44Z',379.0,'Run test_no_remove',15,1,'','','','','f290de8f9597cab0',NULL);
INSERT INTO "jobs" VALUES(138874056189,45514926115,1,5272601827007986976,7756166567012155725,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_node_join_succeeds_when_original_control_plane_is_down','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874056189','2026-11-25T00:55:48Z','2026-11-25T01:12:02Z',974.0,'Run test_node_join_succeeds_when_original_control_plane_is_down',15,1,'','','','','aa6626357ef2c8c7',NULL);
INSERT INTO "jobs" VALUES(138874056210,45514926115,1,5272601827007986976,1287304177846722168,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_annotations.py::test_skip_services_stop_on_remove','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874056210','2026-11-25T00:27:27Z','2026-11-25T00:41:37Z',850.0,'Run test_skip_services_stop_on_remove',15,1,'','','','','fdb5b251e1d6cbc4',NULL);
INSERT INTO "jobs" VALUES(138874056211,45514926115,1,5272601827007986976,8327346274532257147,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_worker_nodes','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874056211','2026-11-25T00:44:25Z','2026-11-25T00:59:59Z',934.0,'Run test_worker_nodes',15,1,'','','','','f600814ee15ec650',NULL);
INSERT INTO "jobs" VALUES(138874056221,45514926115,1,5272601827007986976,4826848027781065744,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_cleanup.py::test_node_cleanup_new_containerd_path','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874056221','2026-11-25T00:27:35Z','2026-11-25T00:32:51Z',316.0,'Run test_node_cleanup_new_containerd_path',15,1,'','','','','9cfe97983f3a5a69',NULL);
INSERT INTO "jobs" VALUES(138874056224,45514926115,1,5272601827007986976,4248028288569174769,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_airgapped.py::test_airgapped_with_proxy','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874056224','2026-11-25T00:27:33Z','2026-11-25T00:43:18Z',945.0,'Run test_airgapped_with_proxy',15,1,'','','','','f1f7aa514e976fc3',NULL);
INSERT INTO "jobs" VALUES(138874056230,45514926115,1,5272601827007986976,3336784062560493244,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_etcd_learner_promotion','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874056230','2026-11-25T00:44:25Z','2026-11-25T00:58:54Z',869.0,'Run test_etcd_learner_promotion',15,1,'','','','','bdbeeb32b7f81078',NULL);
INSERT INTO "jobs" VALUES(138874056234,45514926115,1,5272601827007986976,7068989555618619534,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_concurrent_cp_membership_operations','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874056234','2026-11-25T00:49:01Z','2026-11-25T01:04:31Z',930.0,'Run test_concurrent_cp_membership_operations',15,1,'','','','','d48a71239753bf2b',NULL);
INSERT INTO "jobs" VALUES(138874056297,45514926115,1,5272601827007986976,6826525042822379381,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_concurrent_membership_restart_operations','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874056297','2026-11-25T00:52:56Z','2026-11-25T01:07:43Z',887.0,'Run test_concurrent_membership_restart_operations',15,1,'','','','','e444e8bbba287346',NULL);
INSERT INTO "jobs" VALUES(138874056310,45514926115,1,5272601827007986976,3143124657961596182,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_disa_stig_clustering','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874056310','2026-11-25T00:45:22Z','2026-11-25T01:01:23Z',961.0,'Run test_disa_stig_clustering',15,1,'','','','','d4bce8fad06b9fd4',NULL);
INSERT INTO "jobs" VALUES(138874056351,45514926115,1,5272601827007986976,2193181179406752005,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_cleanup.py::test_node_cleanup','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874056351','2026-11-25T00:27:38Z','2026-11-25T00:51:13Z',1415.0,'Run test_node_cleanup',15,1,'','','','','e6a0fc63534194b6',NULL);
INSERT INTO "jobs" VALUES(138874058092,45514926115,1,5272601827007986976,4509572574723864002,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_node_removal_during_concurrent_join','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874058092','2026-11-25T00:57:16Z','2026-11-25T01:13:37Z',981.0,'Run test_node_removal_during_concurrent_join',15,1,'','','','','8f26075cf61e6819',NULL);
INSERT INTO "jobs" VALUES(138874058200,45514926115,1,5272601827007986976,8208524497391909673,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_cert_refresh','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874058200','2026-11-25T01:07:20Z','2026-11-25T01:22:35Z',915.0,'Run test_cert_refresh',15,1,'','','','','1b353994352e5e1c',NULL);
INSERT INTO "jobs" VALUES(138874058204,45514926115,1,5272601827007986976,8531628513336458581,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_join_worker_with_duplicate_name_rejected','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874058204','2026-11-25T01:09:58Z','2026-11-25T01:24:23Z',865.0,'Run test_join_worker_with_duplicate_name_rejected',15,1,'','','','','8f9308537dc725f6',NULL);
INSERT INTO "jobs" VALUES(138874058215,45514926115,1,5272601827007986976,5505640958385022528,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_join_with_custom_token_name','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874058215','2026-11-25T01:06:19Z','2026-11-25T01:21:52Z',933.0,'Run test_join_with_custom_token_name',15,1,'','','','','cbb87f101d781266',NULL);
INSERT INTO "jobs" VALUES(138874058294,45514926115,1,5272601827007986976,6964673204891189809,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_clustering.py::test_join_cp_with_duplicate_name_rejected','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874058294','2026-11-25T01:08:14Z','2026-11-25T01:24:05Z',951.0,'Run test_join_cp_with_duplicate_name_rejected',15,1,'','','','','85c475198318f337',NULL);
INSERT INTO "jobs" VALUES(138874058661,45514926115,1,5272601827007986976,8814948320143085239,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_clustering_race.py::test_wrong_token_race','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874058661','2026-11-25T01:20:21Z','2026-11-25T01:36:50Z',989.0,'Run test_wrong_token_race',15,1,'','','','','170c68613040961c',NULL);
INSERT INTO "jobs" VALUES(138874058665,45514926115,1,5272601827007986976,6241472316856987584,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_containerd.py::test_containerd','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874058665','2026-11-25T01:22:44Z','2026-11-25T01:36:36Z',832.0,'Run test_containerd',15,1,'','','','','e73dde44dd15cd9e',NULL);
INSERT INTO "jobs" VALUES(138874058668,45514926115,1,5272601827007986976,7785840330297230171,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_control_plane_taints.py::test_control_plane_taints','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874058668','2026-11-25T01:40:15Z','2026-11-25T01:44:38Z',263.0,'Run test_control_plane_taints',15,1,'','','','','3a64943759434bc6',NULL);
INSERT INTO "jobs" VALUES(138874058769,45514926115,1,5272601827007986976,2021453073612121776,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_config_propagation.py::test_config_propagation','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874058769','2026-11-25T01:22:24Z','2026-11-25T01:27:30Z',306.0,'Run test_config_propagation',15,1,'','','','','4de0d2421d8a2163',NULL);
INSERT INTO "jobs" VALUES(138874060310,45514926115,1,5272601827007986976,4517989819913392630,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_dns.py::test_dns_cluster_dns_propagates_to_late_joiners','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874060310','2026-11-25T01:54:11Z','2026-11-25T02:09:28Z',917.0,'Run test_dns_cluster_dns_propagates_to_late_joiners',15,1,'','','','','3c977e4dae1d062b',NULL);
INSERT INTO "jobs" VALUES(138874060454,45514926115,1,5272601827007986976,2710702283242608433,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_dns.py::test_dns_ha_rebalancing','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874060454','2026-11-25T01:51:54Z','2026-11-25T02:06:50Z',896.0,'Run test_dns_ha_rebalancing',15,1,'','','','','4965adefc632d5ea',NULL);
INSERT INTO "jobs" VALUES(138874060549,45514926115,1,5272601827007986976,5996455134349631606,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_external_certificates.py::test_vault_certificates','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874060549','2026-11-25T01:57:07Z','2026-11-25T02:03:11Z',364.0,'Run test_vault_certificates',15,1,'','','','','7ccb62d90e0b2937',NULL);
INSERT INTO "jobs" VALUES(138874060572,45514926115,1,5272601827007986976,5491939323726093949,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_external_certificates.py::test_vault_intermediate_ca','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874060572','2026-11-25T01:56:11Z','2026-11-25T02:01:12Z',301.0,'Run test_vault_intermediate_ca',15,1,'','','','','750c72b1432f00b1',NULL);
INSERT INTO "jobs" VALUES(138874060575,45514926115,1,5272601827007986976,8098600479927501842,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_dns.py::test_dns','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874060575','2026-11-25T01:43:35Z','2026-11-25T01:58:41Z',906.0,'Run test_dns',15,1,'','','','','3d989ad5fdd1cd63',NULL);
INSERT INTO "jobs" VALUES(138874060757,45514926115,1,5272601827007986976,8228492247415688296,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_external_certificates.py::test_partial_refresh','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874060757','2026-11-25T01:57:08Z','2026-11-25T02:16:23Z',1155.0,'Run test_partial_refresh',15,1,'','','','','2ddc73e81db98d31',NULL);
INSERT INTO "jobs" VALUES(138874060872,45514926115,1,5272601827007986976,7503629074181835360,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_external_etcd.py::test_external_etcd','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874060872','2026-11-25T02:00:56Z','2026-11-25T02:35:24Z',2068.0,'Run test_external_etcd',15,1,'','','','','025f8f4cf9ef8622',NULL);
INSERT INTO "jobs" VALUES(138874060884,45514926115,1,5272601827007986976,6614933435947409318,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_fips_images.py::test_fips_images','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874060884','2026-11-25T02:05:49Z','2026-11-25T02:19:59Z',850.0,'Run test_fips_images',15,1,'','','','','95a428acf20c068b',NULL);
INSERT INTO "jobs" VALUES(138874060909,45514926115,1,5272601827007986976,7077401888159820349,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_feature_controller.py::test_feature_controller','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874060909','2026-11-25T02:05:40Z','2026-11-25T03:06:04Z',3624.0,'Run test_feature_controller',15,1,'','','','','7a4b63232208221d',NULL);
INSERT INTO "jobs" VALUES(138874060944,45514926115,1,5272601827007986976,1794786915324169134,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_gateway.py::test_gateway','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874060944','2026-11-25T02:10:13Z','2026-11-25T02:24:28Z',855.0,'Run test_gateway',15,1,'','','','','6c38f6786d8e8c0e',NULL);
INSERT INTO "jobs" VALUES(138874062134,45514926115,1,5272601827007986976,3005577891002492348,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_ingress.py::test_ingress','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874062134','2026-11-25T02:15:27Z','2026-11-25T02:29:27Z',840.0,'Run test_ingress',15,1,'','','','','7e48f01ec3fcb24a',NULL);
INSERT INTO "jobs" VALUES(138874062379,45514926115,1,5272601827007986976,5754509363163597688,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_kubectl.py::test_kubectl','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874062379','2026-11-25T02:15:48Z','2026-11-25T02:30:54Z',906.0,'Run test_kubectl',15,1,'','','','','bd966e24408fb449',NULL);
INSERT INTO "jobs" VALUES(138874062410,45514926115,1,5272601827007986976,3479370045047642975,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_ipv4','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874062410','2026-11-25T02:16:37Z','2026-11-25T02:41:59Z',1522.0,'Run test_loadbalancer_ipv4',15,1,'','','','','4bc5285287e6aeae',NULL);
INSERT INTO "jobs" VALUES(138874062481,45514926115,1,5272601827007986976,4841900647150525261,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_ipv6_only','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874062481','2026-11-25T02:19:18Z','2026-11-25T02:43:52Z',1474.0,'Run test_loadbalancer_ipv6_only',15,1,'','','','','d216e170608d6e51',NULL);
INSERT INTO "jobs" VALUES(138874062504,45514926115,1,5272601827007986976,7783867012484795177,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_ipv6_dualstack','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874062504','2026-11-25T02:21:53Z','2026-11-25T02:46:14Z',1461.0,'Run test_loadbalancer_ipv6_dualstack',15,1,'','','','','fcc5baae93435446',NULL);
INSERT INTO "jobs" VALUES(138874062727,45514926115,1,5272601827007986976,1704408318753147925,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_bgp_single_peer','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874062727','2026-11-25T02:26:00Z','2026-11-25T02:49:51Z',1431.0,'Run test_loadbalancer_bgp_single_peer',15,1,'','','','','66c60ea44e81ccf8',NULL);
INSERT INTO "jobs" VALUES(138874062748,45514926115,1,5272601827007986976,4528816879794418617,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_bgp_multi_peer_annotation','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874062748','2026-11-25T02:27:59Z','2026-11-25T02:51:59Z',1440.0,'Run test_loadbalancer_bgp_multi_peer_annotation',15,1,'','','','','35f73fbfa626fe68',NULL);
INSERT INTO "jobs" VALUES(138874062796,45514926115,1,5272601827007986976,7244552992735704255,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_bgp_advertise_all_pools_annotation','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874062796','2026-11-25T02:33:28Z','2026-11-25T02:58:06Z',1478.0,'Run test_loadbalancer_bgp_advertise_all_pools_annotation',15,1,'','','','','f73f0cc1acb27f79',NULL);
INSERT INTO "jobs" VALUES(138874062928,45514926115,1,5272601827007986976,6762723610637691384,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_bgp_annotation_peers_with_advertise_all_pools','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874062928','2026-11-25T02:36:12Z','2026-11-25T02:59:29Z',1397.0,'Run test_loadbalancer_bgp_annotation_peers_with_advertise_all_pools',15,1,'','','','','f3f4229ddd26290b',NULL);
INSERT INTO "jobs" VALUES(138874063098,45514926115,1,5272601827007986976,2039451668356319422,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_metrics_server.py::test_metrics_server','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874063098','2026-11-25T02:37:10Z','2026-11-25T02:51:48Z',878.0,'Run test_metrics_server',15,1,'','','','','0a66efd9a2002f65',NULL);
INSERT INTO "jobs" VALUES(138874064274,45514926115,1,5272601827007986976,2763647047582861381,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_network.py::test_network','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874064274','2026-11-25T02:38:44Z','2026-11-25T02:54:13Z',929.0,'Run test_network',15,1,'','','','','f2771e93e9d86af2',NULL);
INSERT INTO "jobs" VALUES(138874064661,45514926115,1,5272601827007986976,2202346266234481281,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_networking.py::test_ipv6_only_on_dualstack_infra','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874064661','2026-11-25T02:43:56Z','2026-11-25T02:48:59Z',303.0,'Run test_ipv6_only_on_dualstack_infra',15,1,'','','','','62abb93c0ae8d7f7',NULL);
INSERT INTO "jobs" VALUES(138874064720,45514926115,1,5272601827007986976,7429979914946985454,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_networking.py::test_jumbo','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874064720','2026-11-25T02:45:30Z','2026-11-25T03:01:26Z',956.0,'Run test_jumbo',15,1,'','','','','08c0bd527e13771e',NULL);
INSERT INTO "jobs" VALUES(138874064823,45514926115,1,5272601827007986976,7326153894705912225,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_networking.py::test_dual_nic','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874064823','2026-11-25T02:46:18Z','2026-11-25T03:02:00Z',942.0,'Run test_dual_nic',15,1,'','','','','6e8cb1c05407ad2f',NULL);
INSERT INTO "jobs" VALUES(138874065044,45514926115,1,5272601827007986976,5285235281532089170,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_node_availability_zone.py::test_node_availability_zone[True]','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874065044','2026-11-25T02:51:52Z','2026-11-25T03:07:21Z',929.0,'Run test_node_availability_zone[True]',15,1,'','','','','bb40ddc3376ea7c1',NULL);
INSERT INTO "jobs" VALUES(138874065084,45514926115,1,5272601827007986976,2511144541952828183,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_networking.py::test_with_fan_networking','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874065084','2026-11-25T02:49:03Z','2026-11-25T03:04:12Z',909.0,'Run test_with_fan_networking',15,1,'','','','','4db1fda263e61c48',NULL);
INSERT INTO "jobs" VALUES(138874065438,45514926115,1,5272601827007986976,456567319283042404,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_node_taints.py::test_node_taints','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874065438','2026-11-25T02:52:03Z','2026-11-25T03:07:37Z',934.0,'Run test_node_taints',15,1,'','','','','8be1893d8323d48e',NULL);
INSERT INTO "jobs" VALUES(138874065599,45514926115,1,5272601827007986976,7928141063688976800,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_smoke.py::test_smoke','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874065599','2026-11-25T02:54:17Z','2026-11-25T03:22:41Z',1704.0,'Run test_smoke',15,1,'','','','','dfeaf673308563b9',NULL);
INSERT INTO "jobs" VALUES(138874066501,45514926115,1,252907129527873164,7155530846453764700,4097868688512300027,'Integration (ubuntu:26.04, amd64, latest/edge) / tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_bfd_session','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874066501','2026-11-25T02:19:45Z','2026-11-25T02:29:02Z',557.0,'Run test_loadbalancer_bgp_bfd_session',15,1,'','','','','eb8fa9ef8c5c6a46',NULL);
INSERT INTO "jobs" VALUES(138874066516,45514926115,1,5272601827007986976,4558994298515762570,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_node_availability_zone.py::test_node_availability_zone[False]','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874066516','2026-11-25T02:49:55Z','2026-11-25T03:05:12Z',917.0,'Run test_node_availability_zone[False]',15,1,'','','','','bb40ddc3376ea7c1',NULL);
INSERT INTO "jobs" VALUES(138874066626,45514926115,1,5272601827007986976,626283248852864754,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_snap_services.py::test_snap_services','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874066626','2026-11-25T02:58:10Z','2026-11-25T03:13:18Z',908.0,'Run test_snap_services',15,1,'','','','','57a5fae672fe669b',NULL);
INSERT INTO "jobs" VALUES(138874066753,45514926115,1,5272601827007986976,3875043291561368943,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_storage.py::test_storage','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874066753','2026-11-25T02:59:33Z','2026-11-25T03:13:41Z',848.0,'Run test_storage',15,1,'','','','','00b444820009a354',NULL);
INSERT INTO "jobs" VALUES(138874066982,45514926115,1,5272601827007986976,8818946055540338257,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_user_config.py::test_no_unnecessary_helm_revisions','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874066982','2026-11-25T03:02:04Z','2026-11-25T03:16:14Z',850.0,'Run test_no_unnecessary_helm_revisions',15,1,'','','','','c4dc8d585d42733f',NULL);
INSERT INTO "jobs" VALUES(138874067026,45514926115,1,5272601827007986976,1502040164224341507,4665677964644239986,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874067026','2026-11-25T03:04:14Z','2026-11-25T03:43:47Z',2373.0,'Run test_version_upgrades',16,1,'','','','','c91aba6f97aa36b1',NULL);
INSERT INTO "jobs" VALUES(138874067477,45514926115,1,5272601827007986976,5278883307534541841,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138874067477','2026-11-25T03:05:16Z','2026-11-25T03:25:53Z',1237.0,'Run test_feature_upgrades_inplace',15,1,'','','','','da6ba7b982998d76',NULL);
INSERT INTO "jobs" VALUES(138881993795,45514926115,1,4695633580312792876,0,3238640022474933235,'Run performance tests for ubuntu:26.04-arm64 / Compare Performance Results','Run performance tests for ubuntu:26.04-arm64','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138881993795','2026-11-25T00:38:44Z','2026-11-25T00:39:03Z',19.0,'Compare performance test results',8,1,'','','','','b23345bfac804d7b',NULL);
INSERT INTO "jobs" VALUES(138882880897,45514926115,1,6285576038704721757,0,3238640022474933235,'Run performance tests for ubuntu:26.04-amd64 / Compare Performance Results','Run performance tests for ubuntu:26.04-amd64','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138882880897','2026-11-25T00:40:14Z','2026-11-25T00:40:32Z',18.0,'Compare performance test results',8,1,'','','','','b23345bfac804d7b',NULL);
INSERT INTO "jobs" VALUES(138883649593,45514926115,1,4695633580312792876,0,3238640022474933235,'Run performance tests for ubuntu:22.04-arm64 / Compare Performance Results','Run performance tests for ubuntu:22.04-arm64','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138883649593','2026-11-25T00:41:28Z','2026-11-25T00:41:48Z',20.0,'Compare performance test results',8,1,'','','','','b23345bfac804d7b',NULL);
INSERT INTO "jobs" VALUES(138884076865,45514926115,1,6285576038704721757,0,3238640022474933235,'Run performance tests for ubuntu:22.04-amd64 / Compare Performance Results','Run performance tests for ubuntu:22.04-amd64','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138884076865','2026-11-25T00:41:36Z','2026-11-25T00:41:52Z',16.0,'Compare performance test results',8,1,'','','','','b23345bfac804d7b',NULL);
INSERT INTO "jobs" VALUES(138890915311,45514926115,1,6285576038704721757,0,3238640022474933235,'Run performance tests for ubuntu:24.04-amd64 / Compare Performance Results','Run performance tests for ubuntu:24.04-amd64','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138890915311','2026-11-25T00:45:34Z','2026-11-25T00:45:53Z',19.0,'Compare performance test results',8,1,'','','','','b23345bfac804d7b',NULL);
INSERT INTO "jobs" VALUES(138891002149,45514926115,1,4695633580312792876,0,3238640022474933235,'Run performance tests for ubuntu:24.04-arm64 / Compare Performance Results','Run performance tests for ubuntu:24.04-arm64','https://github.com/canonical/k8s-snap/actions/runs/45514926115/job/138891002149','2026-11-25T00:45:46Z','2026-11-25T00:46:08Z',22.0,'Compare performance test results',8,1,'','','','','b23345bfac804d7b',NULL);
INSERT INTO "jobs" VALUES(139595584529,45725848029,1,252907129527873164,7155530846453764700,4097868688512300027,'Integration (ubuntu:26.04, amd64, latest/edge) / tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_bfd_session','Integration','https://github.com/canonical/k8s-snap/actions/runs/45725848029/job/139595584529','2026-11-26T02:54:26Z','2026-11-26T03:03:08Z',522.0,'Run test_loadbalancer_bgp_bfd_session',15,1,'','','','','eb8fa9ef8c5c6a46',NULL);
INSERT INTO "jobs" VALUES(139595615828,45725848029,1,1939769318328537906,7313142146399926102,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/45725848029/job/139595615828','2026-11-26T03:11:44Z','2026-11-26T03:48:29Z',2205.0,'Run test_version_downgrades_with_rollback',16,1,'','','','','fe86bfc3146f74a7',NULL);
INSERT INTO "jobs" VALUES(139595634409,45725848029,1,928970396406329016,7313142146399926102,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/45725848029/job/139595634409','2026-11-26T03:13:51Z','2026-11-26T04:01:39Z',2868.0,'Run test_version_downgrades_with_rollback',16,1,'','','','','52128313cf55b073',NULL);
INSERT INTO "jobs" VALUES(139595645854,45725848029,1,4695633580312792876,0,5095741496078584704,'Run performance tests for ubuntu:22.04-arm64 / Run performance test with first snap / e2e-tests','Run performance tests for ubuntu:22.04-arm64','https://github.com/canonical/k8s-snap/actions/runs/45725848029/job/139595645854','2026-11-26T00:04:29Z','2026-11-26T00:18:39Z',850.0,'Run all tests',15,1,'','','','','e76f676b00c7a5ca',NULL);
INSERT INTO "jobs" VALUES(139595647903,45725848029,1,4297562881687072844,7155530846453764700,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_bfd_session','Integration','https://github.com/canonical/k8s-snap/actions/runs/45725848029/job/139595647903','2026-11-26T02:55:41Z','2026-11-26T03:04:31Z',530.0,'Run test_loadbalancer_bgp_bfd_session',15,1,'','','','','a98b9f80e69b79d2',NULL);
INSERT INTO "jobs" VALUES(139595652079,45725848029,1,4297562881687072844,1502040164224341507,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.36-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/45725848029/job/139595652079','2026-11-26T03:12:06Z','2026-11-26T03:14:00Z',114.0,'Check out code',4,1,'','','','','f286da8fcade174d',NULL);
INSERT INTO "jobs" VALUES(139595658356,45725848029,1,3585026357146120001,7155530846453764700,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.37-classic/edge) / tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_bfd_session','Integration','https://github.com/canonical/k8s-snap/actions/runs/45725848029/job/139595658356','2026-11-26T02:57:33Z','2026-11-26T03:06:38Z',545.0,'Run test_loadbalancer_bgp_bfd_session',15,1,'','','','','eb8fa9ef8c5c6a46',NULL);
INSERT INTO "jobs" VALUES(139595664050,45725848029,1,7842329448642706937,7155530846453764700,5095741496078584704,'Integration (ubuntu:26.04, arm64, latest/edge) / tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_bfd_session','Integration','https://github.com/canonical/k8s-snap/actions/runs/45725848029/job/139595664050','2026-11-26T02:52:49Z','2026-11-26T02:59:48Z',419.0,'Run test_loadbalancer_bgp_bfd_session',15,1,'','','','','eb8fa9ef8c5c6a46',NULL);
INSERT INTO "jobs" VALUES(139595682710,45725848029,1,57491155393445239,7155530846453764700,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.37-classic/edge) / tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_bfd_session','Integration','https://github.com/canonical/k8s-snap/actions/runs/45725848029/job/139595682710','2026-11-26T02:53:13Z','2026-11-26T03:01:26Z',493.0,'Run test_loadbalancer_bgp_bfd_session',15,1,'','','','','eb8fa9ef8c5c6a46',NULL);
INSERT INTO "jobs" VALUES(139595685391,45725848029,1,2520285257889381072,2422760538260937780,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.35-classic/edge) / tests/test_node_availability_zone.py::test_node_availability_zone[etcd-True]','Integration','https://github.com/canonical/k8s-snap/actions/runs/45725848029/job/139595685391','2026-11-26T03:14:38Z','2026-11-26T03:32:18Z',1060.0,'Run test_node_availability_zone[etcd-True]',15,1,'','','','','5e476d777c28673b',NULL);
INSERT INTO "jobs" VALUES(139595698123,45725848029,1,8257338556929292758,6842633019881208620,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_frr_k8s_bfd_lifecycle','Integration','https://github.com/canonical/k8s-snap/actions/runs/45725848029/job/139595698123','2026-11-26T02:52:14Z','2026-11-26T03:08:19Z',965.0,'Run test_loadbalancer_bgp_frr_k8s_bfd_lifecycle',15,1,'','','','','30310dd88ce5a86b',NULL);
INSERT INTO "jobs" VALUES(139595699449,45725848029,1,8257338556929292758,7155530846453764700,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.36-classic/edge) / tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_bfd_session','Integration','https://github.com/canonical/k8s-snap/actions/runs/45725848029/job/139595699449','2026-11-26T02:59:10Z','2026-11-26T03:15:49Z',999.0,'Run test_loadbalancer_bgp_bfd_session',15,1,'','','','','a98b9f80e69b79d2',NULL);
INSERT INTO "jobs" VALUES(139603183613,45725848029,1,4695633580312792876,0,3238640022474933235,'Run performance tests for ubuntu:26.04-arm64 / Compare Performance Results','Run performance tests for ubuntu:26.04-arm64','https://github.com/canonical/k8s-snap/actions/runs/45725848029/job/139603183613','2026-11-26T00:23:32Z','2026-11-26T00:23:56Z',24.0,'Compare performance test results',8,1,'','','','','b23345bfac804d7b',NULL);
INSERT INTO "jobs" VALUES(139603836496,45725848029,1,6285576038704721757,0,3238640022474933235,'Run performance tests for ubuntu:26.04-amd64 / Compare Performance Results','Run performance tests for ubuntu:26.04-amd64','https://github.com/canonical/k8s-snap/actions/runs/45725848029/job/139603836496','2026-11-26T00:32:53Z','2026-11-26T00:33:08Z',15.0,'Compare performance test results',8,1,'','','','','b23345bfac804d7b',NULL);
INSERT INTO "jobs" VALUES(139603891812,45725848029,1,6285576038704721757,0,3238640022474933235,'Run performance tests for ubuntu:22.04-amd64 / Compare Performance Results','Run performance tests for ubuntu:22.04-amd64','https://github.com/canonical/k8s-snap/actions/runs/45725848029/job/139603891812','2026-11-26T00:34:58Z','2026-11-26T00:35:19Z',21.0,'Compare performance test results',8,1,'','','','','b23345bfac804d7b',NULL);
INSERT INTO "jobs" VALUES(139605250933,45725848029,1,6285576038704721757,0,3238640022474933235,'Run performance tests for ubuntu:24.04-amd64 / Compare Performance Results','Run performance tests for ubuntu:24.04-amd64','https://github.com/canonical/k8s-snap/actions/runs/45725848029/job/139605250933','2026-11-26T00:37:05Z','2026-11-26T00:37:20Z',15.0,'Compare performance test results',8,1,'','','','','b23345bfac804d7b',NULL);
INSERT INTO "jobs" VALUES(139605788084,45725848029,1,4695633580312792876,0,3238640022474933235,'Run performance tests for ubuntu:24.04-arm64 / Compare Performance Results','Run performance tests for ubuntu:24.04-arm64','https://github.com/canonical/k8s-snap/actions/runs/45725848029/job/139605788084','2026-11-26T00:40:12Z','2026-11-26T00:40:30Z',18.0,'Compare performance test results',8,1,'','','','','b23345bfac804d7b',NULL);
INSERT INTO "jobs" VALUES(142283411225,46541976923,1,5980816056462601041,1502040164224341507,8966257805102741743,'Integration (ubuntu:22.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142283411225','2026-12-01T04:08:19Z','2026-12-01T04:46:54Z',2315.0,'Run test_version_upgrades',15,1,'','','','','41a56805a0e2d851',NULL);
INSERT INTO "jobs" VALUES(142283411385,46541976923,1,5980816056462601041,7313142146399926102,8966257805102741743,'Integration (ubuntu:22.04, amd64, latest/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142283411385','2026-12-01T04:07:45Z','2026-12-01T05:15:37Z',4072.0,'Run test_version_downgrades_with_rollback',15,1,'','','','','96e6dfc83ce1e666',NULL);
INSERT INTO "jobs" VALUES(142283976775,46541976923,1,3585026357146120001,8208524497391909673,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.37-classic/edge) / tests/test_clustering.py::test_cert_refresh','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142283976775','2026-12-01T00:33:13Z','2026-12-01T00:38:04Z',291.0,'Run test_cert_refresh',14,1,'','','','','67e65089337e0c18',NULL);
INSERT INTO "jobs" VALUES(142283981652,46541976923,1,3585026357146120001,4841900647150525261,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.37-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_ipv6_only','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142283981652','2026-12-01T01:17:43Z','2026-12-01T01:21:57Z',254.0,'Run test_loadbalancer_ipv6_only',14,1,'','','','','67e65089337e0c18',NULL);
INSERT INTO "jobs" VALUES(142283984461,46541976923,1,3585026357146120001,2202346266234481281,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.37-classic/edge) / tests/test_networking.py::test_ipv6_only_on_dualstack_infra','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142283984461','2026-12-01T01:44:26Z','2026-12-01T01:48:26Z',240.0,'Run test_ipv6_only_on_dualstack_infra',14,1,'','','','','67e65089337e0c18',NULL);
INSERT INTO "jobs" VALUES(142283986140,46541976923,1,3585026357146120001,626283248852864754,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.37-classic/edge) / tests/test_snap_services.py::test_snap_services','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142283986140','2026-12-01T02:19:32Z','2026-12-01T02:22:56Z',204.0,'Run test_snap_services',14,1,'','','','','67e65089337e0c18',NULL);
INSERT INTO "jobs" VALUES(142284020019,46541976923,1,4861522181507758756,5527977302094999079,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.37-classic/edge) / tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_annotation_peers_with_advertise_all_pools','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284020019','2026-12-01T01:06:54Z','2026-12-01T01:08:52Z',118.0,'Run test_loadbalancer_bgp_annotation_peers_with_advertise_all_pools',14,1,'','','','','ce41aa9f5a1fbfa9',NULL);
INSERT INTO "jobs" VALUES(142284033694,46541976923,1,5008331583213847611,5505640958385022528,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.37-classic/edge) / tests/test_clustering.py::test_join_with_custom_token_name','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284033694','2026-12-01T00:45:23Z','2026-12-01T00:50:06Z',283.0,'Run test_join_with_custom_token_name',14,1,'','','','','67e65089337e0c18',NULL);
INSERT INTO "jobs" VALUES(142284037911,46541976923,1,5008331583213847611,3479370045047642975,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.37-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_ipv4','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284037911','2026-12-01T02:13:56Z','2026-12-01T02:19:12Z',316.0,'Run test_loadbalancer_ipv4',14,1,'','','','','67e65089337e0c18',NULL);
INSERT INTO "jobs" VALUES(142284037978,46541976923,1,5008331583213847611,4841900647150525261,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.37-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_ipv6_only','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284037978','2026-12-01T02:16:52Z','2026-12-01T02:24:40Z',468.0,'Run test_loadbalancer_ipv6_only',14,1,'','','','','67e65089337e0c18',NULL);
INSERT INTO "jobs" VALUES(142284038101,46541976923,1,5008331583213847611,2490093336258191091,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.37-classic/edge) / tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_advertise_all_pools_annotation','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284038101','2026-12-01T02:26:00Z','2026-12-01T02:30:48Z',288.0,'Run test_loadbalancer_bgp_advertise_all_pools_annotation',14,1,'','','','','67e65089337e0c18',NULL);
INSERT INTO "jobs" VALUES(142284041695,46541976923,1,5008331583213847611,4558994298515762570,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.37-classic/edge) / tests/test_node_availability_zone.py::test_node_availability_zone[False]','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284041695','2026-12-01T03:07:26Z','2026-12-01T03:12:50Z',324.0,'Run test_node_availability_zone[False]',14,1,'','','','','67e65089337e0c18',NULL);
INSERT INTO "jobs" VALUES(142284041793,46541976923,1,5008331583213847611,5285235281532089170,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.37-classic/edge) / tests/test_node_availability_zone.py::test_node_availability_zone[True]','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284041793','2026-12-01T03:07:30Z','2026-12-01T03:12:54Z',324.0,'Run test_node_availability_zone[True]',14,1,'','','','','67e65089337e0c18',NULL);
INSERT INTO "jobs" VALUES(142284042603,46541976923,1,7941391798915017893,2422760538260937780,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.34-classic/edge) / tests/test_node_availability_zone.py::test_node_availability_zone[etcd-True]','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284042603','2026-12-01T01:17:30Z','2026-12-01T01:27:00Z',570.0,'Run test_node_availability_zone[etcd-True]',14,1,'','','','','2807cefe257bd4ca',NULL);
INSERT INTO "jobs" VALUES(142284042761,46541976923,1,5008331583213847611,7313142146399926102,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284042761','2026-12-01T03:23:15Z','2026-12-01T04:12:13Z',2938.0,'Run test_version_downgrades_with_rollback',15,1,'','','','','52128313cf55b073',NULL);
INSERT INTO "jobs" VALUES(142284153964,46541976923,1,3745192708673609637,5996455134349631606,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.33-classic/edge) / tests/test_external_certificates.py::test_vault_certificates','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284153964','2026-12-01T00:37:37Z','2026-12-01T00:50:36Z',779.0,'Retry Setup LXD',9,NULL,'','','','',NULL,'infra.provisioning.lxd');
INSERT INTO "jobs" VALUES(142284163795,46541976923,1,2629401735963515257,2218571649646182836,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.32-classic/edge) / tests/test_bootstrap.py::test_microk8s_installed','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284163795','2026-12-01T00:11:18Z','2026-12-01T00:15:02Z',224.0,'Run test_microk8s_installed',14,1,'','','','','67e65089337e0c18',NULL);
INSERT INTO "jobs" VALUES(142284164191,46541976923,1,3343702969574093153,2422760538260937780,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.32-classic/edge) / tests/test_node_availability_zone.py::test_node_availability_zone[etcd-True]','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284164191','2026-12-01T00:53:37Z','2026-12-01T00:56:37Z',180.0,'Run test_node_availability_zone[etcd-True]',14,1,'','','','','ce41aa9f5a1fbfa9',NULL);
INSERT INTO "jobs" VALUES(142284166226,46541976923,1,3343702969574093153,5278883307534541841,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.32-classic/edge) / tests/test_version_upgrades.py::test_feature_upgrades_inplace','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284166226','2026-12-01T01:13:23Z','2026-12-01T01:15:51Z',148.0,'Run test_feature_upgrades_inplace',14,1,'','','','','ce41aa9f5a1fbfa9',NULL);
INSERT INTO "jobs" VALUES(142284168487,46541976923,1,2629401735963515257,3875043291561368943,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.32-classic/edge) / tests/test_storage.py::test_storage','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284168487','2026-12-01T00:53:41Z','2026-12-01T00:56:39Z',178.0,'Run test_storage',14,1,'','','','','67e65089337e0c18',NULL);
INSERT INTO "jobs" VALUES(142284169036,46541976923,1,2629401735963515257,8818946055540338257,4097868688512300027,'Integration (ubuntu:26.04, amd64, 1.32-classic/edge) / tests/test_user_config.py::test_no_unnecessary_helm_revisions','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284169036','2026-12-01T00:57:48Z','2026-12-01T01:02:18Z',270.0,'Run test_no_unnecessary_helm_revisions',14,1,'','','','','67e65089337e0c18',NULL);
INSERT INTO "jobs" VALUES(142284183505,46541976923,1,928970396406329016,1221268159672579857,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / tests/test_airgapped.py::test_airgapped_with_image_mirror','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284183505','2026-12-01T00:11:43Z','2026-12-01T00:21:50Z',607.0,'Run test_airgapped_with_image_mirror',14,1,'','','','','67e65089337e0c18',NULL);
INSERT INTO "jobs" VALUES(142284186249,46541976923,1,928970396406329016,2021453073612121776,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / tests/test_config_propagation.py::test_config_propagation','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284186249','2026-12-01T00:42:30Z','2026-12-01T00:46:42Z',252.0,'Run test_config_propagation',14,1,'','','','','67e65089337e0c18',NULL);
INSERT INTO "jobs" VALUES(142284190869,46541976923,1,928970396406329016,3479370045047642975,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_ipv4','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284190869','2026-12-01T01:20:57Z','2026-12-01T01:25:07Z',250.0,'Run test_loadbalancer_ipv4',14,1,'','','','','67e65089337e0c18',NULL);
INSERT INTO "jobs" VALUES(142284233418,46541976923,1,39463913079077356,2021453073612121776,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.32-classic/edge) / tests/test_config_propagation.py::test_config_propagation','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284233418','2026-12-01T00:27:21Z','2026-12-01T00:30:37Z',196.0,'Run test_config_propagation',14,1,'','','','','67e65089337e0c18',NULL);
INSERT INTO "jobs" VALUES(142284259339,46541976923,1,57491155393445239,1794786915324169134,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.37-classic/edge) / tests/test_gateway.py::test_gateway','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284259339','2026-12-01T00:59:21Z','2026-12-01T01:01:49Z',148.0,'Run test_gateway',14,1,'','','','','ce41aa9f5a1fbfa9',NULL);
INSERT INTO "jobs" VALUES(142284268376,46541976923,1,59183182177401916,8098600479927501842,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.32-classic/edge) / tests/test_dns.py::test_dns','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284268376','2026-12-01T00:35:53Z','2026-12-01T00:44:08Z',495.0,'Run test_dns',14,1,'','','','','67e65089337e0c18',NULL);
INSERT INTO "jobs" VALUES(142284268393,46541976923,1,59183182177401916,2193181179406752005,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.32-classic/edge) / tests/test_cleanup.py::test_node_cleanup','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284268393','2026-12-01T00:14:51Z','2026-12-01T00:20:10Z',319.0,'Run test_node_cleanup',14,1,'','','','','67e65089337e0c18',NULL);
INSERT INTO "jobs" VALUES(142284270840,46541976923,1,59183182177401916,7503629074181835360,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.32-classic/edge) / tests/test_external_etcd.py::test_external_etcd','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284270840','2026-12-01T00:46:16Z','2026-12-01T00:52:29Z',373.0,'Run test_external_etcd',14,1,'','','','','67e65089337e0c18',NULL);
INSERT INTO "jobs" VALUES(142284271071,46541976923,1,59183182177401916,2763647047582861381,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.32-classic/edge) / tests/test_network.py::test_network','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284271071','2026-12-01T01:00:18Z','2026-12-01T01:05:42Z',324.0,'Run test_network',14,1,'','','','','67e65089337e0c18',NULL);
INSERT INTO "jobs" VALUES(142284290720,46541976923,1,7424053804413737566,7503629074181835360,5095741496078584704,'Integration (ubuntu:24.04, arm64, 1.34-classic/edge) / tests/test_external_etcd.py::test_external_etcd','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284290720','2026-12-01T00:39:09Z','2026-12-01T00:49:59Z',650.0,'Retry Setup LXD',9,NULL,'','','','',NULL,'infra.provisioning.lxd');
INSERT INTO "jobs" VALUES(142284304307,46541976923,1,7548057081016589128,3479370045047642975,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.37-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_ipv4','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284304307','2026-12-01T01:31:11Z','2026-12-01T01:34:05Z',174.0,'Run test_loadbalancer_ipv4',14,1,'','','','','ce41aa9f5a1fbfa9',NULL);
INSERT INTO "jobs" VALUES(142284306151,46541976923,1,7548057081016589128,7155530846453764700,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.37-classic/edge) / tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_bfd_session','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284306151','2026-12-01T01:58:46Z','2026-12-01T02:01:57Z',191.0,'Run test_loadbalancer_bgp_bfd_session',14,1,'','','','','ce41aa9f5a1fbfa9',NULL);
INSERT INTO "jobs" VALUES(142284308250,46541976923,1,7548057081016589128,5285235281532089170,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.37-classic/edge) / tests/test_node_availability_zone.py::test_node_availability_zone[True]','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284308250','2026-12-01T02:29:03Z','2026-12-01T02:31:38Z',155.0,'Run test_node_availability_zone[True]',14,1,'','','','','ce41aa9f5a1fbfa9',NULL);
INSERT INTO "jobs" VALUES(142284308757,46541976923,1,7548057081016589128,626283248852864754,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.37-classic/edge) / tests/test_snap_services.py::test_snap_services','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284308757','2026-12-01T02:33:48Z','2026-12-01T02:36:53Z',185.0,'Run test_snap_services',14,1,'','','','','ce41aa9f5a1fbfa9',NULL);
INSERT INTO "jobs" VALUES(142284308944,46541976923,1,7548057081016589128,3875043291561368943,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.37-classic/edge) / tests/test_storage.py::test_storage','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284308944','2026-12-01T02:35:32Z','2026-12-01T02:38:57Z',205.0,'Run test_storage',14,1,'','','','','ce41aa9f5a1fbfa9',NULL);
INSERT INTO "jobs" VALUES(142284309376,46541976923,1,7548057081016589128,8818946055540338257,5095741496078584704,'Integration (ubuntu:22.04, arm64, 1.37-classic/edge) / tests/test_user_config.py::test_no_unnecessary_helm_revisions','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284309376','2026-12-01T02:46:10Z','2026-12-01T02:48:46Z',156.0,'Run test_no_unnecessary_helm_revisions',14,1,'','','','','ce41aa9f5a1fbfa9',NULL);
INSERT INTO "jobs" VALUES(142284328070,46541976923,1,7350911824152760869,4826848027781065744,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.32-classic/edge) / tests/test_cleanup.py::test_node_cleanup_new_containerd_path','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284328070','2026-12-01T00:16:12Z','2026-12-01T00:17:54Z',102.0,'Run test_node_cleanup_new_containerd_path',14,1,'','','','','ce41aa9f5a1fbfa9',NULL);
INSERT INTO "jobs" VALUES(142284328155,46541976923,1,7350911824152760869,7079574325907854965,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.32-classic/edge) / tests/test_clustering_dqlite.py::test_control_plane_nodes_dqlite','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284328155','2026-12-01T00:25:35Z','2026-12-01T00:27:18Z',103.0,'Run test_control_plane_nodes_dqlite',14,1,'','','','','ce41aa9f5a1fbfa9',NULL);
INSERT INTO "jobs" VALUES(142284330270,46541976923,1,7350911824152760869,3479370045047642975,5095741496078584704,'Integration (ubuntu:26.04, arm64, 1.32-classic/edge) / tests/test_loadbalancer.py::test_loadbalancer_ipv4','Integration','https://github.com/canonical/k8s-snap/actions/runs/46541976923/job/142284330270','2026-12-01T00:37:02Z','2026-12-01T00:39:43Z',161.0,'Run test_loadbalancer_ipv4',14,1,'','','','','ce41aa9f5a1fbfa9',NULL);
INSERT INTO "jobs" VALUES(143099951755,46775462428,1,3585026357146120001,7313142146399926102,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/46775462428/job/143099951755','2026-12-02T03:26:07Z','2026-12-02T04:32:01Z',3954.0,'Run test_version_downgrades_with_rollback',15,1,'','','','','52128313cf55b073',NULL);
INSERT INTO "jobs" VALUES(143099977243,46775462428,1,8422849808202953681,7313142146399926102,4665677964644239986,'Integration (ubuntu:26.04, arm64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/46775462428/job/143099977243','2026-12-02T01:30:16Z','2026-12-02T02:22:56Z',3160.0,'Run test_version_downgrades_with_rollback',15,1,'','','','','52128313cf55b073',NULL);
INSERT INTO "jobs" VALUES(143099983832,46775462428,1,57491155393445239,7313142146399926102,4665677964644239986,'Integration (ubuntu:26.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/46775462428/job/143099983832','2026-12-02T01:35:19Z','2026-12-02T02:19:49Z',2670.0,'Run test_version_downgrades_with_rollback',15,1,'','','','','52128313cf55b073',NULL);
INSERT INTO "jobs" VALUES(143890991904,47000132162,1,1400677618049810108,1502040164224341507,4665677964644239986,'Integration (ubuntu:22.04, arm64, latest/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/47000132162/job/143890991904','2026-12-03T01:21:05Z','2026-12-03T01:47:45Z',1600.0,'Run test_version_upgrades',15,1,'','','','','f286da8fcade174d',NULL);
INSERT INTO "jobs" VALUES(143891206240,47000132162,1,9022218679442163638,7313142146399926102,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.34-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/47000132162/job/143891206240','2026-12-03T01:44:02Z','2026-12-03T01:46:37Z',155.0,'Setup Python',6,1,'','','','','9752a4b5da618c96',NULL);
INSERT INTO "jobs" VALUES(143891232714,47000132162,1,4305126623212367549,1502040164224341507,4665677964644239986,'Integration (ubuntu:24.04, arm64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_upgrades','Integration','https://github.com/canonical/k8s-snap/actions/runs/47000132162/job/143891232714','2026-12-03T01:14:31Z','2026-12-03T01:51:34Z',2223.0,'Run actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9',23,1,'','','','','0114fa81ec8ad9ae',NULL);
INSERT INTO "jobs" VALUES(143891334295,47000132162,1,5008331583213847611,1221268159672579857,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.37-classic/edge) / tests/test_airgapped.py::test_airgapped_with_image_mirror','Integration','https://github.com/canonical/k8s-snap/actions/runs/47000132162/job/143891334295','2026-12-03T00:13:59Z','2026-12-03T00:31:24Z',1045.0,'Run test_airgapped_with_image_mirror',14,1,'','','','','0e90cd6fe44a85cb',NULL);
INSERT INTO "jobs" VALUES(143891350403,47000132162,1,3106246734259514331,7077401888159820349,4097868688512300027,'Integration (ubuntu:24.04, amd64, 1.35-classic/edge) / tests/test_feature_controller.py::test_feature_controller','Integration','https://github.com/canonical/k8s-snap/actions/runs/47000132162/job/143891350403','2026-12-03T00:57:12Z','2026-12-03T02:04:41Z',4049.0,'Run test_feature_controller',14,1,'','','','','7a4b63232208221d',NULL);
INSERT INTO "jobs" VALUES(144704774499,47232943049,1,5008331583213847611,7313142146399926102,8966257805102741743,'Integration (ubuntu:22.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/47232943049/job/144704774499','2026-12-04T02:49:29Z','2026-12-04T03:22:57Z',2008.0,'Run test_version_downgrades_with_rollback',16,1,'','','','','52128313cf55b073',NULL);
INSERT INTO "jobs" VALUES(144704788533,47232943049,1,3585026357146120001,7313142146399926102,8966257805102741743,'Integration (ubuntu:26.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/47232943049/job/144704788533','2026-12-04T01:36:14Z','2026-12-04T02:07:15Z',1861.0,'Run test_version_downgrades_with_rollback',16,1,'','','','','52128313cf55b073',NULL);
INSERT INTO "jobs" VALUES(144704795888,47232943049,1,4861522181507758756,7313142146399926102,4665677964644239986,'Integration (ubuntu:24.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/47232943049/job/144704795888','2026-12-04T01:29:31Z','2026-12-04T01:59:00Z',1769.0,'Run test_version_downgrades_with_rollback',16,1,'','','','','52128313cf55b073',NULL);
INSERT INTO "jobs" VALUES(144704802724,47232943049,1,928970396406329016,7313142146399926102,8966257805102741743,'Integration (ubuntu:24.04, amd64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/47232943049/job/144704802724','2026-12-04T02:03:47Z','2026-12-04T02:33:04Z',1757.0,'Run test_version_downgrades_with_rollback',16,1,'','','','','52128313cf55b073',NULL);
INSERT INTO "jobs" VALUES(144704808907,47232943049,1,8422849808202953681,7313142146399926102,4665677964644239986,'Integration (ubuntu:26.04, arm64, 1.35-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/47232943049/job/144704808907','2026-12-04T01:26:41Z','2026-12-04T01:29:13Z',152.0,'Retry Setup Python',7,1,'','','','','b97c55de39ca00af',NULL);
INSERT INTO "jobs" VALUES(144704829233,47232943049,1,7011107965064077919,7928141063688976800,4097868688512300027,'Integration (ubuntu:22.04, amd64, 1.36-classic/edge) / tests/test_smoke.py::test_smoke','Integration','https://github.com/canonical/k8s-snap/actions/runs/47232943049/job/144704829233','2026-12-04T02:30:52Z','2026-12-04T02:42:57Z',725.0,'Run test_smoke',15,1,'','','','','22b857ca5e65002d',NULL);
INSERT INTO "jobs" VALUES(144704861273,47232943049,1,57491155393445239,7313142146399926102,4665677964644239986,'Integration (ubuntu:26.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/47232943049/job/144704861273','2026-12-04T01:33:13Z','2026-12-04T02:04:35Z',1882.0,'Run test_version_downgrades_with_rollback',16,1,'','','','','52128313cf55b073',NULL);
INSERT INTO "jobs" VALUES(144704878842,47232943049,1,7548057081016589128,7313142146399926102,4665677964644239986,'Integration (ubuntu:22.04, arm64, 1.37-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/47232943049/job/144704878842','2026-12-04T01:46:49Z','2026-12-04T02:16:38Z',1789.0,'Run test_version_downgrades_with_rollback',16,1,'','','','','52128313cf55b073',NULL);
INSERT INTO "jobs" VALUES(144704883895,47232943049,1,7941391798915017893,7313142146399926102,4665677964644239986,'Integration (ubuntu:22.04, arm64, 1.34-classic/edge) / tests/test_version_upgrades.py::test_version_downgrades_with_rollback','Integration','https://github.com/canonical/k8s-snap/actions/runs/47232943049/job/144704883895','2026-12-04T01:26:42Z','2026-12-04T01:29:29Z',167.0,'Retry Setup Python',7,1,'','','','','b97c55de39ca00af',NULL);
CREATE TABLE retry_outcomes (
    run_id    INTEGER NOT NULL,
    attempt   INTEGER NOT NULL,
    config_id INTEGER NOT NULL REFERENCES configs,
    test_id   INTEGER NOT NULL DEFAULT 0 REFERENCES tests,
    conclusion TEXT NOT NULL,
    PRIMARY KEY (run_id, attempt, config_id, test_id),
    FOREIGN KEY (run_id, attempt) REFERENCES runs ON DELETE CASCADE,
    CHECK (conclusion IN ('success','failure','skipped','cancelled','not_run'))
);
CREATE TABLE router_rules (
    router_rule_id TEXT PRIMARY KEY,
    failure_class  TEXT NOT NULL,
    subclass       TEXT,
    router_version INTEGER NOT NULL,
    CHECK (failure_class IN ('infra.runner','infra.provisioning',
        'external.dependency','ci.config','product.bug','test.bug','unknown'))
);
INSERT INTO "router_rules" VALUES('ci.collect-tests','ci.config','test_collection',1);
INSERT INTO "router_rules" VALUES('ci.download-artifact','ci.config','missing_artifact',1);
INSERT INTO "router_rules" VALUES('ci.snap-artifact-missing','ci.config','missing_artifact',1);
INSERT INTO "router_rules" VALUES('ci.upload-artifact','ci.config','missing_artifact',1);
INSERT INTO "router_rules" VALUES('external.apt','external.dependency','apt',1);
INSERT INTO "router_rules" VALUES('external.checkout','external.dependency','github_api',1);
INSERT INTO "router_rules" VALUES('external.registry','external.dependency','registry',1);
INSERT INTO "router_rules" VALUES('external.snap-download','external.dependency','snap_store',1);
INSERT INTO "router_rules" VALUES('infra.provisioning.lxd','infra.provisioning','lxd_setup',1);
INSERT INTO "router_rules" VALUES('infra.provisioning.multipass','infra.provisioning','multipass_setup',1);
INSERT INTO "router_rules" VALUES('infra.provisioning.prepare-env','infra.provisioning','instance_launch',1);
INSERT INTO "router_rules" VALUES('infra.runner.cleanup','infra.runner','node_cleanup',1);
INSERT INTO "router_rules" VALUES('infra.runner.disk','infra.runner','disk_space',1);
INSERT INTO "router_rules" VALUES('infra.runner.job-timeout','infra.runner','job_timeout',1);
INSERT INTO "router_rules" VALUES('infra.runner.lost','infra.runner','runner_lost',1);
INSERT INTO "router_rules" VALUES('infra.runner.post-step','infra.runner','node_cleanup',1);
INSERT INTO "router_rules" VALUES('infra.runner.setup-job','infra.runner','self_hosted_unavailable',1);
CREATE TABLE run_blocked_jobs (
    run_id INTEGER NOT NULL, attempt INTEGER NOT NULL,
    prepare_job_name TEXT NOT NULL,
    jobs_not_run INTEGER NOT NULL,
    PRIMARY KEY (run_id, attempt, prepare_job_name),
    FOREIGN KEY (run_id, attempt) REFERENCES runs ON DELETE CASCADE
);
CREATE TABLE run_tests_collected (
    run_id INTEGER NOT NULL, attempt INTEGER NOT NULL,
    config_id INTEGER NOT NULL REFERENCES configs,
    count INTEGER NOT NULL,
    PRIMARY KEY (run_id, attempt, config_id),
    FOREIGN KEY (run_id, attempt) REFERENCES runs ON DELETE CASCADE
);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,39463913079077356,42);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,57491155393445239,68);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,59183182177401916,42);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,252907129527873164,68);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,928970396406329016,68);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,1091233360163381197,48);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,1400677618049810108,68);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,1847388962245827946,63);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,1939769318328537906,68);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,2229591086643684489,48);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,2520285257889381072,63);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,2629401735963515257,42);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,3106246734259514331,63);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,3343702969574093153,42);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,3585026357146120001,68);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,3745192708673609637,48);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,3763721250379841717,19);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,4297562881687072844,68);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,4305126623212367549,63);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,4861522181507758756,68);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,5008331583213847611,68);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,5021361477786912939,48);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,5245692204659922052,42);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,5272601827007986976,68);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,5486988883917688915,53);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,5556432238529917213,48);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,5980816056462601041,68);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,6587359407658800065,48);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,7011107965064077919,68);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,7030317622236259600,53);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,7350911824152760869,42);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,7424053804413737566,53);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,7548057081016589128,68);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,7591004629883704910,53);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,7842329448642706937,68);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,7941391798915017893,53);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,7988720352579174466,68);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,8021238233161230949,68);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,8257338556929292758,68);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,8422849808202953681,63);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,8644005367960536592,68);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,8929005144597117276,63);
INSERT INTO "run_tests_collected" VALUES(38325492624,1,9022218679442163638,53);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,39463913079077356,42);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,57491155393445239,68);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,59183182177401916,42);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,252907129527873164,68);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,928970396406329016,68);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,1091233360163381197,48);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,1400677618049810108,68);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,1847388962245827946,63);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,1939769318328537906,68);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,2229591086643684489,48);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,2520285257889381072,63);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,2629401735963515257,42);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,3106246734259514331,63);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,3343702969574093153,42);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,3585026357146120001,68);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,3745192708673609637,48);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,3763721250379841717,19);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,4297562881687072844,68);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,4305126623212367549,63);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,4861522181507758756,68);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,5008331583213847611,68);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,5021361477786912939,48);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,5245692204659922052,42);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,5272601827007986976,68);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,5486988883917688915,53);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,5556432238529917213,48);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,5980816056462601041,68);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,6587359407658800065,48);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,7011107965064077919,68);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,7030317622236259600,53);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,7350911824152760869,42);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,7424053804413737566,53);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,7548057081016589128,68);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,7591004629883704910,53);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,7842329448642706937,68);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,7941391798915017893,53);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,7988720352579174466,68);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,8021238233161230949,68);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,8257338556929292758,68);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,8422849808202953681,63);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,8644005367960536592,68);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,8929005144597117276,63);
INSERT INTO "run_tests_collected" VALUES(38488046943,1,9022218679442163638,53);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,39463913079077356,42);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,57491155393445239,68);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,59183182177401916,42);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,252907129527873164,68);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,928970396406329016,68);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,1091233360163381197,48);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,1400677618049810108,68);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,1847388962245827946,63);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,1939769318328537906,68);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,2229591086643684489,48);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,2520285257889381072,63);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,2629401735963515257,42);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,3106246734259514331,63);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,3343702969574093153,42);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,3585026357146120001,68);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,3745192708673609637,48);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,3763721250379841717,19);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,4297562881687072844,68);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,4305126623212367549,63);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,4861522181507758756,68);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,5008331583213847611,68);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,5021361477786912939,48);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,5245692204659922052,42);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,5272601827007986976,68);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,5486988883917688915,53);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,5556432238529917213,48);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,5980816056462601041,68);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,6587359407658800065,48);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,7011107965064077919,68);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,7030317622236259600,53);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,7350911824152760869,42);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,7424053804413737566,53);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,7548057081016589128,68);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,7591004629883704910,53);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,7842329448642706937,68);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,7941391798915017893,53);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,7988720352579174466,68);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,8021238233161230949,68);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,8257338556929292758,68);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,8422849808202953681,63);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,8644005367960536592,68);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,8929005144597117276,63);
INSERT INTO "run_tests_collected" VALUES(38657906287,1,9022218679442163638,53);
INSERT INTO "run_tests_collected" VALUES(38724191713,1,252907129527873164,1);
INSERT INTO "run_tests_collected" VALUES(38724191713,1,307317102048245150,1);
INSERT INTO "run_tests_collected" VALUES(38724191713,1,1779583852524739363,1);
INSERT INTO "run_tests_collected" VALUES(38724191713,1,1927591458741402256,1);
INSERT INTO "run_tests_collected" VALUES(38724191713,1,2127289629844622228,1);
INSERT INTO "run_tests_collected" VALUES(38724191713,1,2370221460648390218,1);
INSERT INTO "run_tests_collected" VALUES(38724191713,1,2550693840202043947,71);
INSERT INTO "run_tests_collected" VALUES(38724191713,1,3402193015511252103,1);
INSERT INTO "run_tests_collected" VALUES(38724191713,1,3628193709813989487,1);
INSERT INTO "run_tests_collected" VALUES(38724191713,1,4038154381470776859,1);
INSERT INTO "run_tests_collected" VALUES(38724191713,1,4092075405651333149,68);
INSERT INTO "run_tests_collected" VALUES(38724191713,1,4155582108884002727,1);
INSERT INTO "run_tests_collected" VALUES(38724191713,1,4902742081088129638,1);
INSERT INTO "run_tests_collected" VALUES(38724191713,1,5980816056462601041,1);
INSERT INTO "run_tests_collected" VALUES(38724191713,1,6502456178535068011,1);
INSERT INTO "run_tests_collected" VALUES(38724191713,1,6683147435384183865,1);
INSERT INTO "run_tests_collected" VALUES(38724191713,1,6755561279783288489,1);
INSERT INTO "run_tests_collected" VALUES(38724191713,1,6876558505920354276,1);
INSERT INTO "run_tests_collected" VALUES(38724191713,1,7205917354559600615,68);
INSERT INTO "run_tests_collected" VALUES(38724191713,1,7353609852708904873,1);
INSERT INTO "run_tests_collected" VALUES(38724191713,1,7596240380327380732,1);
INSERT INTO "run_tests_collected" VALUES(38724191713,1,8220957159329979319,71);
INSERT INTO "run_tests_collected" VALUES(38724191713,1,8595485535314956053,1);
INSERT INTO "run_tests_collected" VALUES(38724191713,1,8644005367960536592,1);
INSERT INTO "run_tests_collected" VALUES(38724191713,1,8674595619230192579,1);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,39463913079077356,42);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,57491155393445239,68);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,59183182177401916,42);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,252907129527873164,68);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,928970396406329016,68);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,1091233360163381197,48);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,1400677618049810108,68);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,1847388962245827946,63);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,1939769318328537906,68);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,2229591086643684489,48);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,2520285257889381072,63);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,2629401735963515257,42);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,3106246734259514331,63);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,3343702969574093153,42);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,3585026357146120001,68);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,3745192708673609637,48);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,3763721250379841717,19);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,4297562881687072844,68);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,4305126623212367549,63);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,4861522181507758756,68);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,5008331583213847611,68);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,5021361477786912939,48);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,5245692204659922052,42);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,5272601827007986976,68);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,5486988883917688915,53);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,5556432238529917213,48);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,5980816056462601041,68);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,6587359407658800065,48);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,7011107965064077919,68);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,7030317622236259600,53);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,7350911824152760869,42);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,7424053804413737566,53);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,7548057081016589128,68);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,7591004629883704910,53);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,7842329448642706937,68);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,7941391798915017893,53);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,7988720352579174466,68);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,8021238233161230949,68);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,8257338556929292758,68);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,8422849808202953681,63);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,8644005367960536592,68);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,8929005144597117276,63);
INSERT INTO "run_tests_collected" VALUES(38724235406,1,9022218679442163638,53);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,39463913079077356,42);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,57491155393445239,68);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,59183182177401916,42);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,252907129527873164,68);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,928970396406329016,68);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,1091233360163381197,48);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,1400677618049810108,68);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,1847388962245827946,63);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,1939769318328537906,68);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,2229591086643684489,48);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,2520285257889381072,63);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,2629401735963515257,42);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,3106246734259514331,63);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,3343702969574093153,42);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,3585026357146120001,68);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,3745192708673609637,48);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,3763721250379841717,19);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,4297562881687072844,68);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,4305126623212367549,63);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,4861522181507758756,68);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,5008331583213847611,68);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,5021361477786912939,48);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,5245692204659922052,42);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,5272601827007986976,68);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,5486988883917688915,53);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,5556432238529917213,48);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,5980816056462601041,68);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,6587359407658800065,48);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,7011107965064077919,68);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,7030317622236259600,53);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,7350911824152760869,42);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,7424053804413737566,53);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,7548057081016589128,68);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,7591004629883704910,53);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,7842329448642706937,68);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,7941391798915017893,53);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,7988720352579174466,68);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,8021238233161230949,68);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,8257338556929292758,68);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,8422849808202953681,63);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,8644005367960536592,68);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,8929005144597117276,63);
INSERT INTO "run_tests_collected" VALUES(39081428042,1,9022218679442163638,53);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,39463913079077356,42);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,57491155393445239,68);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,59183182177401916,42);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,252907129527873164,68);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,928970396406329016,68);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,1091233360163381197,48);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,1400677618049810108,68);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,1847388962245827946,63);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,1939769318328537906,68);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,2229591086643684489,48);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,2520285257889381072,63);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,2629401735963515257,42);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,3106246734259514331,63);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,3343702969574093153,42);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,3585026357146120001,68);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,3745192708673609637,48);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,3763721250379841717,19);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,4297562881687072844,68);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,4305126623212367549,63);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,4861522181507758756,68);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,5008331583213847611,68);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,5021361477786912939,48);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,5245692204659922052,42);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,5272601827007986976,68);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,5486988883917688915,53);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,5556432238529917213,48);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,5980816056462601041,68);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,6587359407658800065,48);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,7011107965064077919,68);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,7030317622236259600,53);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,7350911824152760869,42);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,7424053804413737566,53);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,7548057081016589128,68);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,7591004629883704910,53);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,7842329448642706937,68);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,7941391798915017893,53);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,7988720352579174466,68);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,8021238233161230949,68);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,8257338556929292758,68);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,8422849808202953681,63);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,8644005367960536592,68);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,8929005144597117276,63);
INSERT INTO "run_tests_collected" VALUES(39179160270,1,9022218679442163638,53);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,39463913079077356,42);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,57491155393445239,68);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,59183182177401916,42);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,252907129527873164,68);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,928970396406329016,68);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,1091233360163381197,48);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,1400677618049810108,68);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,1847388962245827946,63);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,1939769318328537906,68);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,2229591086643684489,48);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,2520285257889381072,63);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,2629401735963515257,42);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,3106246734259514331,63);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,3343702969574093153,42);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,3585026357146120001,68);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,3745192708673609637,48);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,3763721250379841717,19);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,4297562881687072844,68);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,4305126623212367549,63);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,4861522181507758756,68);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,5008331583213847611,68);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,5021361477786912939,48);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,5245692204659922052,42);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,5272601827007986976,68);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,5486988883917688915,53);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,5556432238529917213,48);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,5980816056462601041,68);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,6587359407658800065,48);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,7011107965064077919,68);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,7030317622236259600,53);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,7350911824152760869,42);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,7424053804413737566,53);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,7548057081016589128,68);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,7591004629883704910,53);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,7842329448642706937,68);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,7941391798915017893,53);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,7988720352579174466,68);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,8021238233161230949,68);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,8257338556929292758,68);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,8422849808202953681,63);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,8644005367960536592,68);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,8929005144597117276,63);
INSERT INTO "run_tests_collected" VALUES(39345422766,1,9022218679442163638,53);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,39463913079077356,66);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,57491155393445239,96);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,59183182177401916,66);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,252907129527873164,102);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,928970396406329016,96);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,1091233360163381197,71);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,1400677618049810108,102);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,1847388962245827946,93);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,1939769318328537906,91);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,2229591086643684489,71);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,2520285257889381072,93);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,2629401735963515257,66);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,3106246734259514331,93);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,3343702969574093153,66);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,3585026357146120001,96);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,3745192708673609637,71);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,3763721250379841717,50);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,4297562881687072844,91);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,4305126623212367549,93);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,4861522181507758756,96);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,5008331583213847611,96);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,5021361477786912939,71);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,5245692204659922052,66);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,5272601827007986976,91);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,5486988883917688915,81);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,5556432238529917213,71);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,5980816056462601041,102);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,6587359407658800065,71);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,7011107965064077919,91);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,7030317622236259600,81);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,7350911824152760869,66);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,7424053804413737566,81);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,7548057081016589128,96);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,7591004629883704910,81);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,7842329448642706937,102);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,7941391798915017893,81);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,7988720352579174466,102);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,8021238233161230949,91);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,8257338556929292758,91);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,8422849808202953681,93);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,8644005367960536592,102);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,8929005144597117276,93);
INSERT INTO "run_tests_collected" VALUES(45086465853,1,9022218679442163638,81);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,39463913079077356,42);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,57491155393445239,68);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,59183182177401916,42);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,252907129527873164,71);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,928970396406329016,68);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,1091233360163381197,48);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,1400677618049810108,71);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,1847388962245827946,65);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,1939769318328537906,68);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,2229591086643684489,48);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,2520285257889381072,65);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,2629401735963515257,42);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,3106246734259514331,65);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,3343702969574093153,42);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,3585026357146120001,68);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,3745192708673609637,48);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,3763721250379841717,19);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,4297562881687072844,68);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,4305126623212367549,65);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,4861522181507758756,68);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,5008331583213847611,68);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,5021361477786912939,48);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,5245692204659922052,42);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,5272601827007986976,68);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,5486988883917688915,53);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,5556432238529917213,48);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,5980816056462601041,71);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,6587359407658800065,48);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,7011107965064077919,68);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,7030317622236259600,53);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,7350911824152760869,42);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,7424053804413737566,53);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,7548057081016589128,68);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,7591004629883704910,53);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,7842329448642706937,71);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,7941391798915017893,53);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,7988720352579174466,71);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,8021238233161230949,68);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,8257338556929292758,68);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,8422849808202953681,65);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,8644005367960536592,71);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,8929005144597117276,65);
INSERT INTO "run_tests_collected" VALUES(45293896009,1,9022218679442163638,53);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,39463913079077356,42);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,57491155393445239,68);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,59183182177401916,42);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,252907129527873164,73);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,928970396406329016,68);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,1091233360163381197,48);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,1400677618049810108,73);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,1847388962245827946,65);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,1939769318328537906,68);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,2229591086643684489,48);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,2520285257889381072,65);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,2629401735963515257,42);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,3106246734259514331,65);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,3343702969574093153,42);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,3585026357146120001,68);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,3745192708673609637,48);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,3763721250379841717,19);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,4297562881687072844,68);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,4305126623212367549,65);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,4861522181507758756,68);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,5008331583213847611,68);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,5021361477786912939,48);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,5245692204659922052,42);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,5272601827007986976,68);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,5486988883917688915,53);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,5556432238529917213,48);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,5980816056462601041,73);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,6587359407658800065,48);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,7011107965064077919,68);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,7030317622236259600,53);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,7350911824152760869,42);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,7424053804413737566,53);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,7548057081016589128,68);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,7591004629883704910,53);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,7842329448642706937,73);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,7941391798915017893,53);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,7988720352579174466,73);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,8021238233161230949,68);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,8257338556929292758,68);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,8422849808202953681,65);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,8644005367960536592,73);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,8929005144597117276,65);
INSERT INTO "run_tests_collected" VALUES(45403479776,1,9022218679442163638,53);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,39463913079077356,42);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,57491155393445239,68);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,59183182177401916,42);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,252907129527873164,73);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,928970396406329016,68);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,1091233360163381197,48);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,1400677618049810108,73);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,1847388962245827946,65);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,1939769318328537906,68);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,2229591086643684489,48);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,2520285257889381072,65);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,2629401735963515257,42);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,3106246734259514331,65);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,3343702969574093153,42);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,3585026357146120001,68);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,3745192708673609637,48);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,3763721250379841717,19);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,4297562881687072844,68);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,4305126623212367549,65);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,4861522181507758756,68);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,5008331583213847611,68);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,5021361477786912939,48);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,5245692204659922052,42);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,5272601827007986976,68);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,5486988883917688915,53);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,5556432238529917213,48);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,5980816056462601041,73);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,6587359407658800065,48);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,7011107965064077919,68);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,7030317622236259600,53);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,7350911824152760869,42);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,7424053804413737566,53);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,7548057081016589128,68);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,7591004629883704910,53);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,7842329448642706937,73);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,7941391798915017893,53);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,7988720352579174466,73);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,8021238233161230949,68);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,8257338556929292758,68);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,8422849808202953681,65);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,8644005367960536592,73);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,8929005144597117276,65);
INSERT INTO "run_tests_collected" VALUES(45514926115,1,9022218679442163638,53);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,39463913079077356,42);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,57491155393445239,70);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,59183182177401916,42);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,252907129527873164,73);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,928970396406329016,70);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,1091233360163381197,48);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,1400677618049810108,73);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,1847388962245827946,65);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,1939769318328537906,70);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,2229591086643684489,48);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,2520285257889381072,65);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,2629401735963515257,42);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,3106246734259514331,65);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,3343702969574093153,42);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,3585026357146120001,70);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,3745192708673609637,48);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,3763721250379841717,19);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,4297562881687072844,70);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,4305126623212367549,65);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,4861522181507758756,70);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,5008331583213847611,70);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,5021361477786912939,48);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,5245692204659922052,42);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,5272601827007986976,70);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,5486988883917688915,53);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,5556432238529917213,48);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,5980816056462601041,73);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,6587359407658800065,48);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,7011107965064077919,70);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,7030317622236259600,53);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,7350911824152760869,42);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,7424053804413737566,53);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,7548057081016589128,70);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,7591004629883704910,53);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,7842329448642706937,73);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,7941391798915017893,53);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,7988720352579174466,73);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,8021238233161230949,70);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,8257338556929292758,70);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,8422849808202953681,65);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,8644005367960536592,73);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,8929005144597117276,65);
INSERT INTO "run_tests_collected" VALUES(45725848029,1,9022218679442163638,53);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,39463913079077356,42);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,57491155393445239,70);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,59183182177401916,42);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,252907129527873164,73);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,928970396406329016,70);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,1091233360163381197,48);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,1400677618049810108,73);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,1847388962245827946,65);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,1939769318328537906,70);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,2229591086643684489,48);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,2520285257889381072,65);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,2629401735963515257,42);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,3106246734259514331,65);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,3343702969574093153,42);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,3585026357146120001,70);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,3745192708673609637,48);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,3763721250379841717,19);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,4297562881687072844,70);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,4305126623212367549,65);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,4861522181507758756,70);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,5008331583213847611,70);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,5021361477786912939,48);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,5245692204659922052,42);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,5272601827007986976,70);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,5486988883917688915,53);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,5556432238529917213,48);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,5980816056462601041,73);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,6587359407658800065,48);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,7011107965064077919,70);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,7030317622236259600,53);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,7350911824152760869,42);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,7424053804413737566,53);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,7548057081016589128,70);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,7591004629883704910,53);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,7842329448642706937,73);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,7941391798915017893,53);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,7988720352579174466,73);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,8021238233161230949,70);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,8257338556929292758,70);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,8422849808202953681,65);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,8644005367960536592,73);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,8929005144597117276,65);
INSERT INTO "run_tests_collected" VALUES(46541976923,1,9022218679442163638,53);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,39463913079077356,42);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,59183182177401916,42);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,7988720352579174466,73);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,8929005144597117276,65);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,252907129527873164,73);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,5008331583213847611,70);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,7842329448642706937,73);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,7591004629883704910,53);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,3106246734259514331,65);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,3343702969574093153,42);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,1847388962245827946,65);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,5245692204659922052,42);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,3585026357146120001,70);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,4297562881687072844,70);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,4861522181507758756,70);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,2520285257889381072,65);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,1091233360163381197,48);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,928970396406329016,70);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,3745192708673609637,48);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,1939769318328537906,70);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,8422849808202953681,65);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,7011107965064077919,70);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,7350911824152760869,42);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,1400677618049810108,73);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,5272601827007986976,70);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,4305126623212367549,65);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,8257338556929292758,70);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,5021361477786912939,48);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,57491155393445239,70);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,5486988883917688915,53);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,8644005367960536592,73);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,7548057081016589128,70);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,7941391798915017893,53);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,6587359407658800065,48);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,7030317622236259600,53);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,8021238233161230949,70);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,2229591086643684489,48);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,5556432238529917213,48);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,7424053804413737566,53);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,2629401735963515257,42);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,9022218679442163638,53);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,5980816056462601041,73);
INSERT INTO "run_tests_collected" VALUES(47232943049,1,3763721250379841717,19);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,5556432238529917213,48);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,7030317622236259600,53);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,7842329448642706937,73);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,59183182177401916,42);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,3343702969574093153,42);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,8021238233161230949,70);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,8257338556929292758,70);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,7350911824152760869,42);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,1400677618049810108,73);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,7011107965064077919,70);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,252907129527873164,73);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,2629401735963515257,42);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,8422849808202953681,65);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,1091233360163381197,48);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,3585026357146120001,70);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,5021361477786912939,48);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,57491155393445239,70);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,39463913079077356,42);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,8644005367960536592,73);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,2520285257889381072,65);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,2229591086643684489,48);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,4297562881687072844,70);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,7548057081016589128,70);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,5980816056462601041,73);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,1939769318328537906,70);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,9022218679442163638,53);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,4305126623212367549,65);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,6587359407658800065,48);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,8929005144597117276,65);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,3745192708673609637,48);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,5486988883917688915,53);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,7591004629883704910,53);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,5272601827007986976,70);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,4861522181507758756,70);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,928970396406329016,70);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,1847388962245827946,65);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,7941391798915017893,53);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,7988720352579174466,73);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,7424053804413737566,53);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,5008331583213847611,70);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,3106246734259514331,65);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,5245692204659922052,42);
INSERT INTO "run_tests_collected" VALUES(47000132162,1,3763721250379841717,19);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,8644005367960536592,73);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,252907129527873164,73);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,7030317622236259600,53);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,3106246734259514331,65);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,3745192708673609637,48);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,5980816056462601041,73);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,59183182177401916,42);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,39463913079077356,42);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,7011107965064077919,70);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,1400677618049810108,73);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,1939769318328537906,70);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,9022218679442163638,53);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,7988720352579174466,73);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,6587359407658800065,48);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,5245692204659922052,42);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,4297562881687072844,70);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,1091233360163381197,48);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,3585026357146120001,70);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,2520285257889381072,65);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,7548057081016589128,70);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,7350911824152760869,42);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,8422849808202953681,65);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,7941391798915017893,53);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,5486988883917688915,53);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,7842329448642706937,73);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,57491155393445239,70);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,4861522181507758756,70);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,928970396406329016,70);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,7424053804413737566,53);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,2629401735963515257,42);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,2229591086643684489,48);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,5556432238529917213,48);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,5272601827007986976,70);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,8257338556929292758,70);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,8929005144597117276,65);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,1847388962245827946,65);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,5008331583213847611,70);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,3343702969574093153,42);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,8021238233161230949,70);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,4305126623212367549,65);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,7591004629883704910,53);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,5021361477786912939,48);
INSERT INTO "run_tests_collected" VALUES(46775462428,1,3763721250379841717,19);
CREATE TABLE runner_labels (
    runner_id INTEGER NOT NULL REFERENCES runners ON DELETE CASCADE,
    label     TEXT NOT NULL,
    PRIMARY KEY (runner_id, label)
);
INSERT INTO "runner_labels" VALUES(3238640022474933235,'ubuntu-latest');
INSERT INTO "runner_labels" VALUES(4097868688512300027,'ubuntu-24.04');
INSERT INTO "runner_labels" VALUES(4665677964644239986,'arm64');
INSERT INTO "runner_labels" VALUES(4665677964644239986,'linux');
INSERT INTO "runner_labels" VALUES(4665677964644239986,'noble');
INSERT INTO "runner_labels" VALUES(4665677964644239986,'self-hosted');
INSERT INTO "runner_labels" VALUES(4665677964644239986,'xlarge');
INSERT INTO "runner_labels" VALUES(5095741496078584704,'ubuntu-24.04-arm');
INSERT INTO "runner_labels" VALUES(8966257805102741743,'amd64');
INSERT INTO "runner_labels" VALUES(8966257805102741743,'linux');
INSERT INTO "runner_labels" VALUES(8966257805102741743,'noble');
INSERT INTO "runner_labels" VALUES(8966257805102741743,'self-hosted');
INSERT INTO "runner_labels" VALUES(8966257805102741743,'xlarge');
CREATE TABLE runners (
    runner_id   INTEGER PRIMARY KEY,
    label_key   TEXT NOT NULL UNIQUE,
    self_hosted INTEGER NOT NULL
);
INSERT INTO "runners" VALUES(3238640022474933235,'ubuntu-latest',0);
INSERT INTO "runners" VALUES(4097868688512300027,'ubuntu-24.04',0);
INSERT INTO "runners" VALUES(4665677964644239986,'arm64,linux,noble,self-hosted,xlarge',1);
INSERT INTO "runners" VALUES(5095741496078584704,'ubuntu-24.04-arm',0);
INSERT INTO "runners" VALUES(8966257805102741743,'amd64,linux,noble,self-hosted,xlarge',1);
CREATE TABLE runs (
    run_id  INTEGER NOT NULL,
    attempt INTEGER NOT NULL,
    workflow_id INTEGER NOT NULL REFERENCES workflows,
    event TEXT, head_branch TEXT, head_sha TEXT, pr_number INTEGER,
    created_at TEXT, started_at TEXT, completed_at TEXT NOT NULL,
    conclusion TEXT NOT NULL,

    jobs_total     INTEGER NOT NULL,
    jobs_success   INTEGER NOT NULL,
    jobs_failure   INTEGER NOT NULL,
    jobs_skipped   INTEGER NOT NULL,
    jobs_cancelled INTEGER NOT NULL,
    runner_minutes_total  REAL NOT NULL DEFAULT 0,
    runner_minutes_failed REAL NOT NULL DEFAULT 0,

    ingest_version INTEGER NOT NULL,
    PRIMARY KEY (run_id, attempt)
);
INSERT INTO "runs" VALUES(38325492624,1,6837901422638880802,'schedule','main','9abe9bc02b073066bdfcaa70cdf8ba5390abc3a8',NULL,'2026-10-13T00:05:23Z','2026-10-13T00:05:23Z','2026-10-13T03:14:04Z','failure',2555,2522,33,0,0,26680.42,1091.18,1);
INSERT INTO "runs" VALUES(38488046943,1,6837901422638880802,'schedule','main','9abe9bc02b073066bdfcaa70cdf8ba5390abc3a8',NULL,'2026-10-14T00:04:38Z','2026-10-14T00:04:38Z','2026-10-14T04:51:52Z','failure',2555,2506,49,0,0,25938.03,720.7,1);
INSERT INTO "runs" VALUES(38657906287,1,6837901422638880802,'schedule','main','9abe9bc02b073066bdfcaa70cdf8ba5390abc3a8',NULL,'2026-10-15T00:04:42Z','2026-10-15T00:04:42Z','2026-10-15T04:55:24Z','failure',2555,2498,57,0,0,25580.43,761.75,1);
INSERT INTO "runs" VALUES(38724191713,1,7672858923462292708,'workflow_dispatch','validate/KU-6577-coredns-1-47-upgrade','8db75cf895687e1ac3e2871b7a041c3788b39b42',2924,'2026-10-15T10:59:57Z','2026-10-15T10:59:57Z','2026-10-15T15:00:11Z','failure',337,315,21,1,0,5553.7,732.9,1);
INSERT INTO "runs" VALUES(38724235406,1,6837901422638880802,'workflow_dispatch','validate/KU-6577-coredns-1-47-upgrade','8db75cf895687e1ac3e2871b7a041c3788b39b42',2924,'2026-10-15T11:00:17Z','2026-10-15T11:00:17Z','2026-10-15T16:31:53Z','failure',2555,2501,53,1,0,25353.23,528.5,1);
INSERT INTO "runs" VALUES(39081428042,1,6837901422638880802,'schedule','main','432cdf0538ed51a71368069214d7a480f3b31621',NULL,'2026-10-18T00:04:44Z','2026-10-18T00:04:44Z','2026-10-19T01:16:35Z','failure',2555,2492,30,0,33,73047.02,808.68,1);
INSERT INTO "runs" VALUES(39179160270,1,6837901422638880802,'schedule','main','432cdf0538ed51a71368069214d7a480f3b31621',NULL,'2026-10-19T00:05:04Z','2026-10-19T00:05:04Z','2026-10-19T11:37:56Z','failure',2555,2509,46,0,0,25285.53,706.55,1);
INSERT INTO "runs" VALUES(39345422766,1,6837901422638880802,'schedule','main','432cdf0538ed51a71368069214d7a480f3b31621',NULL,'2026-10-20T00:04:20Z','2026-10-20T00:04:20Z','2026-10-20T09:32:24Z','failure',2555,2525,29,0,1,26627.53,863.33,1);
INSERT INTO "runs" VALUES(45086465853,1,6837901422638880802,'schedule','main','505f196b7b9335dd9b248c174ed822f8c2376e8e',NULL,'2026-11-23T00:02:45Z','2026-11-23T00:02:45Z','2026-11-23T04:39:16Z','failure',3726,3713,10,3,0,28387.98,167.58,1);
INSERT INTO "runs" VALUES(45293896009,1,6837901422638880802,'schedule','main','47c85115b1ce74a3587fac256daed33cedffe58b',NULL,'2026-11-24T00:02:49Z','2026-11-24T00:02:49Z','2026-11-24T04:07:04Z','failure',2585,2577,8,0,0,25307.15,68.22,1);
INSERT INTO "runs" VALUES(45403479776,1,6837901422638880802,'workflow_dispatch','main','8d9782449ff35729e5b5627e818e7ceb817f0087',NULL,'2026-11-24T13:26:37Z','2026-11-24T13:26:37Z','2026-11-24T18:17:13Z','failure',2597,2575,19,3,0,25912.47,248.3,1);
INSERT INTO "runs" VALUES(45514926115,1,6837901422638880802,'schedule','main','8d9782449ff35729e5b5627e818e7ceb817f0087',NULL,'2026-11-25T00:02:45Z','2026-11-25T00:02:45Z','2026-11-25T04:33:57Z','failure',2597,2226,371,0,0,28744.3,6966.08,1);
INSERT INTO "runs" VALUES(45725848029,1,6837901422638880802,'schedule','main','89ffddf9eeb7e1aea1070227122fdc63c92f9bdc',NULL,'2026-11-26T00:02:44Z','2026-11-26T00:02:44Z','2026-11-26T04:54:37Z','failure',2621,2603,17,1,0,25624.75,194.38,1);
INSERT INTO "runs" VALUES(46541976923,1,6837901422638880802,'schedule','main','681f9c5aeda0489e51f9cfc0837e1b7678c30c61',NULL,'2026-12-01T00:03:32Z','2026-12-01T00:03:32Z','2026-12-01T08:24:37Z','failure',2591,2549,40,0,2,26130.33,330.5,1);
INSERT INTO "runs" VALUES(46775462428,1,6837901422638880802,'schedule','main','ed05daff8d413b3a4b33a076eec6347691171389',NULL,'2026-12-02T00:03:19Z','2026-12-02T00:03:19Z','2026-12-02T05:14:31Z','failure',2591,2588,3,0,0,25628.83,163.07,1);
INSERT INTO "runs" VALUES(47000132162,1,6837901422638880802,'schedule','main','28ec787bcf7b9568784f76e85eb22640298009fc',NULL,'2026-12-03T00:04:02Z','2026-12-03T00:04:02Z','2026-12-03T05:38:24Z','failure',2591,2584,5,0,2,26407.53,151.2,1);
INSERT INTO "runs" VALUES(47232943049,1,6837901422638880802,'schedule','main','bbb52a4e3c009f74bd210f4cf428cf104c60d70b',NULL,'2026-12-04T00:03:34Z','2026-12-04T00:03:34Z','2026-12-04T05:02:56Z','failure',2591,2582,9,0,0,28634.57,201.83,1);
CREATE TABLE schema_meta (key TEXT PRIMARY KEY, value TEXT NOT NULL);
INSERT INTO "schema_meta" VALUES('schema_version','1');
INSERT INTO "schema_meta" VALUES('ruleset_version','5');
CREATE TABLE signature_classifications (
    signature_id  TEXT NOT NULL REFERENCES signatures ON DELETE CASCADE,
    substrate     TEXT NOT NULL DEFAULT '*',
    ruleset_version INTEGER NOT NULL,
    failure_class TEXT NOT NULL,
    subclass      TEXT,
    rule_id       TEXT,
    confidence    REAL,
    classified_by TEXT NOT NULL,
    classified_at TEXT NOT NULL,
    PRIMARY KEY (signature_id, substrate, ruleset_version, classified_by),
    CHECK (failure_class IN ('infra.runner','infra.provisioning',
        'external.dependency','ci.config','product.bug','test.bug','unknown')),
    CHECK (classified_by IN ('rules','human'))
);
INSERT INTO "signature_classifications" VALUES('00b444820009a354','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('00b444820009a354','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('00b444820009a354','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('025f8f4cf9ef8622','*',2,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('025f8f4cf9ef8622','*',3,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('025f8f4cf9ef8622','*',4,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('08c0bd527e13771e','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('08c0bd527e13771e','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('08c0bd527e13771e','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('092cc8cd74024629','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('092cc8cd74024629','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('092cc8cd74024629','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('0a66efd9a2002f65','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('0a66efd9a2002f65','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('0a66efd9a2002f65','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('0fd8ad952ddf64bc','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('0fd8ad952ddf64bc','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('0fd8ad952ddf64bc','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('170c68613040961c','*',2,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('170c68613040961c','*',3,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('170c68613040961c','*',4,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('1876eb4438ae5539','*',1,'product.bug','snap_install_failure','product-snap-install-failure',1.0,'rules','2026-10-16T09:01:37.623141+00:00');
INSERT INTO "signature_classifications" VALUES('1b353994352e5e1c','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('1b353994352e5e1c','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('1b353994352e5e1c','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('238e8243f76ddc60','*',2,'external.dependency','snap_store','external-snap-store',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('238e8243f76ddc60','*',3,'external.dependency','snap_store','external-snap-store',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('238e8243f76ddc60','*',4,'external.dependency','snap_store','external-snap-store',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('2807cefe257bd4ca','*',2,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('2807cefe257bd4ca','*',3,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('2807cefe257bd4ca','*',4,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('2968f86e61478acc','*',2,'product.bug','containerd','product-containerd-image-import',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('2968f86e61478acc','*',3,'product.bug','containerd','product-containerd-image-import',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('2968f86e61478acc','*',4,'product.bug','containerd','product-containerd-image-import',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('2d7b7be43282962c','*',1,'product.bug','snap_install_failure','product-snap-install-failure',1.0,'rules','2026-10-16T09:01:37.623141+00:00');
INSERT INTO "signature_classifications" VALUES('2ddc73e81db98d31','*',2,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('2ddc73e81db98d31','*',3,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('2ddc73e81db98d31','*',4,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('31bad0ec48a537c6','*',2,'product.bug','apiserver_unreachable','product-apiserver-unreachable',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('31bad0ec48a537c6','*',3,'product.bug','apiserver_unreachable','product-apiserver-unreachable',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('31bad0ec48a537c6','*',4,'product.bug','apiserver_unreachable','product-apiserver-unreachable',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('338a064e4326070e','*',2,'product.bug','service_restart','product-service-restarts',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('338a064e4326070e','*',3,'product.bug','service_restart','product-service-restarts',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('338a064e4326070e','*',4,'product.bug','service_restart','product-service-restarts',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('35868fe40d79058d','*',2,'product.bug','service_not_active','product-service-not-active',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('35868fe40d79058d','*',3,'product.bug','service_not_active','product-service-not-active',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('35868fe40d79058d','*',4,'product.bug','service_not_active','product-service-not-active',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('35f73fbfa626fe68','*',2,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('35f73fbfa626fe68','*',3,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('35f73fbfa626fe68','*',4,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('3c977e4dae1d062b','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('3c977e4dae1d062b','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('3c977e4dae1d062b','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('3d989ad5fdd1cd63','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('3d989ad5fdd1cd63','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('3d989ad5fdd1cd63','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('3edf2fe7bc127e88','*',2,'product.bug','bootstrap_failure','product-bootstrap-failure',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('3edf2fe7bc127e88','*',3,'product.bug','bootstrap_failure','product-bootstrap-failure',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('3edf2fe7bc127e88','*',4,'product.bug','bootstrap_failure','product-bootstrap-failure',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('3f67d1d6ddf0b4c6','*',1,'product.bug','snap_install_failure','product-snap-install-failure',1.0,'rules','2026-10-15T19:37:47.768639+00:00');
INSERT INTO "signature_classifications" VALUES('40a71c1cc7cfb11b','*',2,'external.dependency','snap_store','external-snap-store',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('40a71c1cc7cfb11b','*',3,'external.dependency','snap_store','external-snap-store',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('40a71c1cc7cfb11b','*',4,'external.dependency','snap_store','external-snap-store',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('462cdded92e7dfaf','*',2,'external.dependency','snap_store','external-snap-store',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('462cdded92e7dfaf','*',3,'external.dependency','snap_store','external-snap-store',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('462cdded92e7dfaf','*',4,'external.dependency','snap_store','external-snap-store',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('48953aa3948b65e4','*',1,'product.bug','snap_install_failure','product-snap-install-failure',1.0,'rules','2026-10-15T19:37:47.768639+00:00');
INSERT INTO "signature_classifications" VALUES('493c2cab7d5d0deb','*',2,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('493c2cab7d5d0deb','*',3,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('493c2cab7d5d0deb','*',4,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('4965adefc632d5ea','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('4965adefc632d5ea','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('4965adefc632d5ea','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('4bc5285287e6aeae','*',2,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('4bc5285287e6aeae','*',3,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('4bc5285287e6aeae','*',4,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('4db1fda263e61c48','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('4db1fda263e61c48','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('4db1fda263e61c48','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('4de0d2421d8a2163','*',2,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('4de0d2421d8a2163','*',3,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('4de0d2421d8a2163','*',4,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('53e161f93a3b80b6','*',2,'external.dependency','docs_links','external-docs-linkcheck',0.8,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('53e161f93a3b80b6','*',3,'external.dependency','docs_links','external-docs-linkcheck',0.8,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('53e161f93a3b80b6','*',4,'external.dependency','docs_links','external-docs-linkcheck',0.8,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('57a5fae672fe669b','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('57a5fae672fe669b','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('57a5fae672fe669b','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('5dbf53faff6a3521','*',1,'product.bug','snap_install_failure','product-snap-install-failure',1.0,'rules','2026-10-15T19:37:47.768639+00:00');
INSERT INTO "signature_classifications" VALUES('61f4723c5bc89911','*',1,'product.bug','snap_install_failure','product-snap-install-failure',1.0,'rules','2026-10-16T09:01:37.623141+00:00');
INSERT INTO "signature_classifications" VALUES('62abb93c0ae8d7f7','*',2,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('62abb93c0ae8d7f7','*',3,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('62abb93c0ae8d7f7','*',4,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('6499c2f11365ee64','*',1,'product.bug','snap_install_failure','product-snap-install-failure',1.0,'rules','2026-10-15T19:37:47.768639+00:00');
INSERT INTO "signature_classifications" VALUES('66adee858b167618','*',1,'product.bug','networking','product-gateway-ip-missing',1.0,'rules','2026-10-15T19:37:47.768639+00:00');
INSERT INTO "signature_classifications" VALUES('66c60ea44e81ccf8','*',2,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('66c60ea44e81ccf8','*',3,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('66c60ea44e81ccf8','*',4,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('6c38f6786d8e8c0e','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('6c38f6786d8e8c0e','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('6c38f6786d8e8c0e','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('6e8cb1c05407ad2f','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('6e8cb1c05407ad2f','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('6e8cb1c05407ad2f','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('7182be53fd6c8293','*',1,'product.bug','snap_install_failure','product-snap-install-failure',1.0,'rules','2026-10-15T19:37:47.768639+00:00');
INSERT INTO "signature_classifications" VALUES('7296136bc38d37ff','*',2,'product.bug','service_restart','product-service-restarts',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('7296136bc38d37ff','*',3,'product.bug','service_restart','product-service-restarts',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('7296136bc38d37ff','*',4,'product.bug','service_restart','product-service-restarts',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('750c72b1432f00b1','*',2,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('750c72b1432f00b1','*',3,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('750c72b1432f00b1','*',4,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('753ae9e6b747fa57','*',3,'external.dependency','artifact_service','external-artifact-service',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('753ae9e6b747fa57','*',4,'external.dependency','artifact_service','external-artifact-service',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('7a4b63232208221d','*',2,'product.bug','cluster_never_ready','product-cluster-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('7a4b63232208221d','*',3,'product.bug','cluster_never_ready','product-cluster-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('7a4b63232208221d','*',4,'product.bug','cluster_never_ready','product-cluster-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('7ccb62d90e0b2937','*',2,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('7ccb62d90e0b2937','*',3,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('7ccb62d90e0b2937','*',4,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('7e48f01ec3fcb24a','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('7e48f01ec3fcb24a','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('7e48f01ec3fcb24a','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('85c475198318f337','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('85c475198318f337','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('85c475198318f337','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('8a8179322e40f6ad','*',4,'external.dependency','pypi','external-pypi',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('8b9dd86abcd0a895','*',2,'external.dependency','snap_store','external-snap-store',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('8b9dd86abcd0a895','*',3,'external.dependency','snap_store','external-snap-store',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('8b9dd86abcd0a895','*',4,'external.dependency','snap_store','external-snap-store',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('8be1893d8323d48e','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('8be1893d8323d48e','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('8be1893d8323d48e','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('8f26075cf61e6819','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('8f26075cf61e6819','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('8f26075cf61e6819','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('8f9308537dc725f6','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('8f9308537dc725f6','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('8f9308537dc725f6','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('95a428acf20c068b','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('95a428acf20c068b','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('95a428acf20c068b','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('98c571d67e23aed8','*',4,'external.dependency','github','external-github',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('9cfe97983f3a5a69','*',2,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('9cfe97983f3a5a69','*',3,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('9cfe97983f3a5a69','*',4,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('a934445a5476c39d','*',2,'product.bug','service_not_active','product-service-should-be-inactive',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('a934445a5476c39d','*',3,'product.bug','service_not_active','product-service-should-be-inactive',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('a934445a5476c39d','*',4,'product.bug','service_not_active','product-service-should-be-inactive',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('a9849d4684ceb073','*',2,'external.dependency','snap_store','external-snap-store',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('a9849d4684ceb073','*',3,'external.dependency','snap_store','external-snap-store',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('a9849d4684ceb073','*',4,'external.dependency','snap_store','external-snap-store',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('aa6626357ef2c8c7','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('aa6626357ef2c8c7','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('aa6626357ef2c8c7','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('b23345bfac804d7b','*',3,'test.bug','harness_bug','test-missing-subunit',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('b23345bfac804d7b','*',4,'test.bug','harness_bug','test-missing-subunit',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('b2fdc843a67d0cf8','*',2,'product.bug','service_panic','product-service-panic',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('b2fdc843a67d0cf8','*',3,'product.bug','service_panic','product-service-panic',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('b2fdc843a67d0cf8','*',4,'product.bug','service_panic','product-service-panic',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('baa0ed1c73cbdc79','*',2,'external.dependency','snap_store','external-snap-store',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('baa0ed1c73cbdc79','*',3,'external.dependency','snap_store','external-snap-store',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('baa0ed1c73cbdc79','*',4,'external.dependency','snap_store','external-snap-store',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('bacb2e3f1e53eb91','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('bacb2e3f1e53eb91','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('bacb2e3f1e53eb91','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('bb40ddc3376ea7c1','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('bb40ddc3376ea7c1','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('bb40ddc3376ea7c1','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('bd966e24408fb449','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('bd966e24408fb449','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('bd966e24408fb449','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('bdbeeb32b7f81078','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('bdbeeb32b7f81078','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('bdbeeb32b7f81078','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('c4dc8d585d42733f','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('c4dc8d585d42733f','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('c4dc8d585d42733f','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('c6b1e9b8ae19cfed','*',1,'product.bug','snap_install_failure','product-snap-install-failure',1.0,'rules','2026-10-15T19:37:47.768639+00:00');
INSERT INTO "signature_classifications" VALUES('c91aba6f97aa36b1','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('c91aba6f97aa36b1','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('c91aba6f97aa36b1','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('cbb87f101d781266','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('cbb87f101d781266','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('cbb87f101d781266','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('cfdad54817091717','*',2,'external.dependency','pypi','external-pypi',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('cfdad54817091717','*',3,'external.dependency','pypi','external-pypi',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('cfdad54817091717','*',4,'external.dependency','pypi','external-pypi',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('d0f909e833a5044a','*',2,'product.bug','service_not_active','product-service-not-active',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('d0f909e833a5044a','*',3,'product.bug','service_not_active','product-service-not-active',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('d0f909e833a5044a','*',4,'product.bug','service_not_active','product-service-not-active',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('d216e170608d6e51','*',2,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('d216e170608d6e51','*',3,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('d216e170608d6e51','*',4,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('d48a71239753bf2b','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('d48a71239753bf2b','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('d48a71239753bf2b','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('d49471bb9fa612d0','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('d49471bb9fa612d0','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('d49471bb9fa612d0','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('d4bce8fad06b9fd4','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('d4bce8fad06b9fd4','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('d4bce8fad06b9fd4','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('d5861ca66ee2d9b4','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('d5861ca66ee2d9b4','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('d5861ca66ee2d9b4','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('d722795db15ed246','*',1,'product.bug','networking','product-gateway-ip-missing',1.0,'rules','2026-10-16T09:01:37.623141+00:00');
INSERT INTO "signature_classifications" VALUES('d722795db15ed246','*',2,'product.bug','networking','product-gateway-ip-missing',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('d722795db15ed246','*',3,'product.bug','networking','product-gateway-ip-missing',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('d722795db15ed246','*',4,'product.bug','networking','product-gateway-ip-missing',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('d87b7eabd6dd7094','*',1,'external.dependency','apt','external-apt',1.0,'rules','2026-10-16T09:01:37.623141+00:00');
INSERT INTO "signature_classifications" VALUES('d87b7eabd6dd7094','*',2,'ci.config','apt_index_missing','ci-apt-index-missing',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('d87b7eabd6dd7094','*',3,'ci.config','apt_index_missing','ci-apt-index-missing',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('d87b7eabd6dd7094','*',4,'ci.config','apt_index_missing','ci-apt-index-missing',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('da6ba7b982998d76','*',2,'product.bug','upgrade_failure','product-feature-upgrade-incomplete',0.7,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('da6ba7b982998d76','*',3,'product.bug','upgrade_failure','product-feature-upgrade-incomplete',0.7,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('da6ba7b982998d76','*',4,'product.bug','upgrade_failure','product-feature-upgrade-incomplete',0.7,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('dfeaf673308563b9','*',2,'product.bug','cluster_never_ready','product-cluster-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('dfeaf673308563b9','*',3,'product.bug','cluster_never_ready','product-cluster-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('dfeaf673308563b9','*',4,'product.bug','cluster_never_ready','product-cluster-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('e0ac6b603e274f49','*',2,'product.bug','service_restart','product-service-restarts',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('e0ac6b603e274f49','*',3,'product.bug','service_restart','product-service-restarts',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('e0ac6b603e274f49','*',4,'product.bug','service_restart','product-service-restarts',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('e444e8bbba287346','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('e444e8bbba287346','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('e444e8bbba287346','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('e5c836d564d13b3e','*',1,'product.bug','snap_install_failure','product-snap-install-failure',1.0,'rules','2026-10-16T09:01:37.623141+00:00');
INSERT INTO "signature_classifications" VALUES('e6a0fc63534194b6','*',2,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('e6a0fc63534194b6','*',3,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('e6a0fc63534194b6','*',4,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('e73dde44dd15cd9e','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('e73dde44dd15cd9e','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('e73dde44dd15cd9e','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('edd44007115ea059','*',2,'product.bug','conformance','product-cncf-conformance',0.7,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('edd44007115ea059','*',3,'product.bug','conformance','product-cncf-conformance',0.7,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('edd44007115ea059','*',4,'product.bug','conformance','product-cncf-conformance',0.7,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('f1f7aa514e976fc3','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('f1f7aa514e976fc3','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('f1f7aa514e976fc3','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('f2730b03db60b443','*',1,'product.bug','snap_install_failure','product-snap-install-failure',1.0,'rules','2026-10-16T09:01:37.623141+00:00');
INSERT INTO "signature_classifications" VALUES('f2771e93e9d86af2','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('f2771e93e9d86af2','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('f2771e93e9d86af2','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('f290de8f9597cab0','*',2,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('f290de8f9597cab0','*',3,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('f290de8f9597cab0','*',4,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('f3f4229ddd26290b','*',2,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('f3f4229ddd26290b','*',3,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('f3f4229ddd26290b','*',4,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('f600814ee15ec650','*',2,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('f600814ee15ec650','*',3,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('f600814ee15ec650','*',4,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('f73f0cc1acb27f79','*',2,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('f73f0cc1acb27f79','*',3,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('f73f0cc1acb27f79','*',4,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('f860f86f49a4fc22','*',1,'product.bug','snap_install_failure','product-snap-install-failure',1.0,'rules','2026-10-16T09:01:37.623141+00:00');
INSERT INTO "signature_classifications" VALUES('fcc5baae93435446','*',2,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('fcc5baae93435446','*',3,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('fcc5baae93435446','*',4,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('fdb5b251e1d6cbc4','*',2,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('fdb5b251e1d6cbc4','*',3,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('fdb5b251e1d6cbc4','*',4,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('fe86bfc3146f74a7','*',2,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-11-26T10:42:20.913121+00:00');
INSERT INTO "signature_classifications" VALUES('fe86bfc3146f74a7','*',3,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-11-26T11:08:52.389418+00:00');
INSERT INTO "signature_classifications" VALUES('fe86bfc3146f74a7','*',4,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-12-03T09:02:13.833713+00:00');
INSERT INTO "signature_classifications" VALUES('00b444820009a354','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('0114fa81ec8ad9ae','*',5,'external.dependency','artifact_service','external-artifact-service-unable',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('025f8f4cf9ef8622','*',5,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('08c0bd527e13771e','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('092cc8cd74024629','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('0a66efd9a2002f65','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('0fd8ad952ddf64bc','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('170c68613040961c','*',5,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('1b353994352e5e1c','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('22b857ca5e65002d','*',5,'product.bug','service_restart','product-service-restarts',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('238e8243f76ddc60','*',5,'external.dependency','snap_store','external-snap-store',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('2807cefe257bd4ca','*',5,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('2968f86e61478acc','*',5,'product.bug','containerd','product-containerd-image-import',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('2ddc73e81db98d31','*',5,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('31bad0ec48a537c6','*',5,'product.bug','apiserver_unreachable','product-apiserver-unreachable',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('338a064e4326070e','*',5,'product.bug','service_restart','product-service-restarts',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('35868fe40d79058d','*',5,'product.bug','service_not_active','product-service-not-active',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('35f73fbfa626fe68','*',5,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('3c977e4dae1d062b','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('3d989ad5fdd1cd63','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('3edf2fe7bc127e88','*',5,'product.bug','bootstrap_failure','product-bootstrap-failure',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('40a71c1cc7cfb11b','*',5,'external.dependency','snap_store','external-snap-store',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('462cdded92e7dfaf','*',5,'external.dependency','snap_store','external-snap-store',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('493c2cab7d5d0deb','*',5,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('4965adefc632d5ea','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('4bc5285287e6aeae','*',5,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('4db1fda263e61c48','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('4de0d2421d8a2163','*',5,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('53e161f93a3b80b6','*',5,'external.dependency','docs_links','external-docs-linkcheck',0.8,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('57a5fae672fe669b','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('62abb93c0ae8d7f7','*',5,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('66c60ea44e81ccf8','*',5,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('67e65089337e0c18','*',5,'test.bug','harness_bug','test-registry-fixture',0.6,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('6c38f6786d8e8c0e','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('6e8cb1c05407ad2f','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('7296136bc38d37ff','*',5,'product.bug','service_restart','product-service-restarts',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('750c72b1432f00b1','*',5,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('753ae9e6b747fa57','*',5,'external.dependency','artifact_service','external-artifact-service',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('7a4b63232208221d','*',5,'product.bug','cluster_never_ready','product-cluster-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('7ccb62d90e0b2937','*',5,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('7e48f01ec3fcb24a','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('85c475198318f337','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('8a8179322e40f6ad','*',5,'external.dependency','pypi','external-pypi',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('8b9dd86abcd0a895','*',5,'external.dependency','snap_store','external-snap-store',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('8be1893d8323d48e','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('8f26075cf61e6819','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('8f9308537dc725f6','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('95a428acf20c068b','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('98c571d67e23aed8','*',5,'external.dependency','github','external-github',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('9cfe97983f3a5a69','*',5,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('a05776bd6c3fe80a','*',5,'infra.provisioning','lxd','infra-lxd-version-packet',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('a934445a5476c39d','*',5,'product.bug','service_not_active','product-service-should-be-inactive',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('a9849d4684ceb073','*',5,'external.dependency','snap_store','external-snap-store',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('aa6626357ef2c8c7','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('b23345bfac804d7b','*',5,'test.bug','harness_bug','test-missing-subunit',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('b2fdc843a67d0cf8','*',5,'product.bug','service_panic','product-service-panic',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('b97c55de39ca00af','*',5,'external.dependency','pypi','external-pypi',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('baa0ed1c73cbdc79','*',5,'external.dependency','snap_store','external-snap-store',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('bacb2e3f1e53eb91','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('bb40ddc3376ea7c1','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('bd966e24408fb449','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('bdbeeb32b7f81078','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('c4dc8d585d42733f','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('c91aba6f97aa36b1','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('cbb87f101d781266','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('ce41aa9f5a1fbfa9','*',5,'test.bug','harness_bug','test-registry-fixture',0.6,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('cfdad54817091717','*',5,'external.dependency','pypi','external-pypi',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('d0f909e833a5044a','*',5,'product.bug','service_not_active','product-service-not-active',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('d216e170608d6e51','*',5,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('d48a71239753bf2b','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('d49471bb9fa612d0','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('d4bce8fad06b9fd4','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('d5861ca66ee2d9b4','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('d722795db15ed246','*',5,'product.bug','networking','product-gateway-ip-missing',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('d87b7eabd6dd7094','*',5,'ci.config','apt_index_missing','ci-apt-index-missing',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('da6ba7b982998d76','*',5,'product.bug','upgrade_failure','product-feature-upgrade-incomplete',0.7,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('dfeaf673308563b9','*',5,'product.bug','cluster_never_ready','product-cluster-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('e0ac6b603e274f49','*',5,'product.bug','service_restart','product-service-restarts',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('e444e8bbba287346','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('e6a0fc63534194b6','*',5,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('e73dde44dd15cd9e','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('e76f676b00c7a5ca','*',5,'test.bug','race_condition','test-snap-change-in-progress',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('edd44007115ea059','*',5,'product.bug','conformance','product-cncf-conformance',0.7,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('f1f7aa514e976fc3','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('f2771e93e9d86af2','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('f286da8fcade174d','*',5,'external.dependency','github','external-github-git',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('f290de8f9597cab0','*',5,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('f3f4229ddd26290b','*',5,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('f600814ee15ec650','*',5,'product.bug','node_not_ready','product-node-never-ready',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('f73f0cc1acb27f79','*',5,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('fcc5baae93435446','*',5,'product.bug','wait_for_timeout','product-wait-for-timeout',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('fdb5b251e1d6cbc4','*',5,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
INSERT INTO "signature_classifications" VALUES('fe86bfc3146f74a7','*',5,'product.bug','join_failure','product-join-failure',1.0,'rules','2026-12-04T06:44:01.820191+00:00');
CREATE TABLE signatures (
    signature_id TEXT PRIMARY KEY,
    normalised_pattern TEXT NOT NULL,
    exemplar_excerpt   TEXT NOT NULL,
    exemplar_job_id    INTEGER,
    normaliser_version INTEGER NOT NULL,
    extractor_version  INTEGER NOT NULL,
    state TEXT NOT NULL DEFAULT 'active',
    quarantined_at TEXT, quarantine_expires_at TEXT,
    CHECK (state IN ('active','quarantined','fixed','wontfix'))
);
INSERT INTO "signatures" VALUES('002ffa955d3a1a22','File "<workspace> line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.12/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', "bash -c export $(grep -v ''^#'' /etc/environment | xargs) && /snap/k8s/current/bin/ctr images push --plain-http <ip>:5000/canonical/k8s-snap/pause:3.10"]'' returned non-zero exit status 1.','  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 87, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-4-71647d-registry'', ''--'', ''bash'', ''-c'', "bash -c export $(grep -v ''^#'' /etc/environment | xargs) && /snap/k8s/current/bin/ctr images push --plain-http 10.27.203.50:5000/canonical/k8s-snap/pause:3.10"]'' returned non-zero exit status 1.',116172651379,1,1,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('00b444820009a354','File "<workspace>/tests/integration/tests/test_storage.py", line <n>, in test_storage
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_storage.py", line 29, in test_storage
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873390577,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('0114fa81ec8ad9ae','##[error]Failed to CreateArtifact: Unable to make request: ECONNRESET','##[error]Failed to CreateArtifact: Unable to make request: ECONNRESET',143891232714,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('025f8f4cf9ef8622','File "<workspace>/tests/integration/tests/test_external_etcd.py", line <n>, in test_external_etcd
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s x-wait-for dns --timeout 20m'']'' returned non-zero exit status 1.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_external_etcd.py", line 40, in test_external_etcd
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 92, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-0448d3'', ''--'', ''bash'', ''-c'', ''k8s x-wait-for dns --timeout 20m'']'' returned non-zero exit status 1.',138873384044,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('062d20cf83048b49','ERROR: No matching distribution found for coverage==7.2.5','ERROR: No matching distribution found for coverage==7.2.5',138873114228,4,3,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('07c6112aab64f685','File "<workspace>/tests/integration/tests/test_external_certificates.py", line <n>, in test_vault_certificates
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s kubectl apply -f -'']'' returned non-zero exit status 1.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_external_certificates.py", line 451, in test_vault_certificates
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 87, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-1cdcb1'', ''--'', ''bash'', ''-c'', ''k8s kubectl apply -f -'']'' returned non-zero exit status 1.',116172569408,2,2,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('080cc59d6f79599f','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_upgrades
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''snap refresh --classic k8s --channel latest/edge/classic --amend'']'' returned non-zero exit status 1.','File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 135, in test_version_upgrades
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 88, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-69761b'', ''--'', ''bash'', ''-c'', ''snap refresh --classic k8s --channel latest/edge/classic --amend'']'' returned non-zero exit status 1.',117828156785,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('08c0bd527e13771e','File "<workspace>/tests/integration/tests/test_networking.py", line <n>, in test_jumbo
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_networking.py", line 195, in test_jumbo
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873388501,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('092cc8cd74024629','File "<workspace>/tests/integration/tests/test_clustering.py", line <n>, in test_concurrent_worker_membership_operations
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_clustering.py", line 334, in test_concurrent_worker_membership_operations
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873379151,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('0a3da64f34765623','File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''file'', ''push'', ''/tmp/core22.assert'', ''<instance>/tmp/core22.assert'']'' returned non-zero exit status 1.','  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 87, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''file'', ''push'', ''/tmp/core22.assert'', ''k8s-integration-1-345c3e-registry/tmp/core22.assert'']'' returned non-zero exit status 1.',117828162188,4,3,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('0a66efd9a2002f65','File "<workspace>/tests/integration/tests/test_metrics_server.py", line <n>, in test_metrics_server
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_metrics_server.py", line 17, in test_metrics_server
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873388047,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('0bcfe822f34e357a','File "<workspace>/tests/integration/tests/test_loadbalancer_bgp.py", line <n>, in test_loadbalancer_bgp_bfd_session
File "<workspace>/tests/integration/.tox/integration/lib/python3.<n>/site-packages/tenacity/__init__.py", line <n>, in __call__
result = fn(*args, **kwargs)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in _exec
raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''{\n "<ip>":{\n "neighborAddr":"<ip>",\n "remoteAs":65000,\n "localAs":65001,\n "localAsReplaceAsDualAs":false,\n "nbrExternalLink":true,\n "localRole":"undefined",\n "remoteRole":"undefined",\n "hostname":"<instance>",\n "bgpVersion":4,\n "remoteRouterId":"<ip>",\n "localRouterId":"<ip>",\n "bgpState":"Established",\n "bgpTimerUpMsec":55000,\n "bgpTimerUpString":"<ipv6>",\n "bgpTimerUpEstablishedEpoch":1795573605,\n...[truncated 3757 chars]...l":"<ipv6>",\n "nexthopLocal":"<ipv6>",\n "bgpConnection":"sharedNetwork",\n "connectRetryTimer":30,\n "estimatedRttInMsecs":0,\n "bfdHoldTimerExpireInMsecs":9000,\n "bfdHoldTimerExpired":false,\n "readThread":"on",\n "writeThread":"on",\n "peerBfdInfo":{\n "type":"single hop",\n "detectMultiplier":3,\n "rxMinInterval":300,\n "txMinInterval":300,\n "status":"Down",\n "lastUpdate":"<ipv6>"\n }\n }\n}\n'' stderr=''''','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_loadbalancer_bgp.py", line 624, in test_loadbalancer_bgp_bfd_session
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 553, in __call__
    result = fn(*args, **kwargs)
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 182, in _exec
    raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''{\n  "10.205.96.247":{\n    "neighborAddr":"10.205.96.247",\n    "remoteAs":65000,\n    "localAs":65001,\n    "localAsReplaceAsDualAs":false,\n    "nbrExternalLink":true,\n    "localRole":"undefined",\n    "remoteRole":"undefined",\n    "hostname":"k8s-integration-2-43cdff",\n    "bgpVersion":4,\n    "remoteRouterId":"10.205.96.247",\n    "localRouterId":"10.205.96.218",\n    "bgpState":"Established",\n    "bgpTimerUpMsec":55000,\n    "bgpTimerUpString":"00:00:55",\n    "bgpTimerUpEstablishedEpoch":1795573605,\n...[truncated 3757 chars]...l":"fd42:3c75:5f93:c279:216:3eff:fe20:56e0",\n    "nexthopLocal":"fe80::216:3eff:fe20:56e0",\n    "bgpConnection":"sharedNetwork",\n    "connectRetryTimer":30,\n    "estimatedRttInMsecs":0,\n    "bfdHoldTimerExpireInMsecs":9000,\n    "bfdHoldTimerExpired":false,\n    "readThread":"on",\n    "writeThread":"on",\n    "peerBfdInfo":{\n      "type":"single hop",\n      "detectMultiplier":3,\n      "rxMinInterval":300,\n      "txMinInterval":300,\n      "status":"Down",\n      "lastUpdate":"0:00:00:20"\n    }\n  }\n}\n'' stderr=''''',138874066501,3,3,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('0e90cd6fe44a85cb','File "<workspace>/tests/integration/tests/test_airgapped.py", line <n>, in test_airgapped_with_image_mirror
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', "bash -c export $(grep -v ''^#'' /etc/environment | xargs) && /snap/k8s/current/bin/ctr images push --plain-http <ip>:5000/canonical/k8s-snap/pause:3.10"]'' returned non-zero exit status 1.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_airgapped.py", line 203, in test_airgapped_with_image_mirror
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 87, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-4-71647d-registry'', ''--'', ''bash'', ''-c'', "bash -c export $(grep -v ''^#'' /etc/environment | xargs) && /snap/k8s/current/bin/ctr images push --plain-http 10.27.203.50:5000/canonical/k8s-snap/pause:3.10"]'' returned non-zero exit status 1.',116172651379,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('0fd8ad952ddf64bc','File "<workspace>/tests/integration/tests/test_clustering.py", line <n>, in test_mixed_concurrent_membership_operations
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_clustering.py", line 374, in test_mixed_concurrent_membership_operations
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873379183,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('12b87410a67e88a1','[command]/usr/bin/git version
git version 2.55.0
Temporarily overriding HOME=''<workspace>'' before making global git config changes
Adding repository directory to the temporary git global config as a safe directory
[command]/usr/bin/git config --global --add safe.directory <workspace>
[command]/usr/bin/git config --local --name-only --get-regexp core\.sshCommand
[command]/usr/bin/git submodule foreach --recursive sh -c "git config --local --name-only --get-regexp ''core\.sshCommand'' && git config --local --unset-all ''core.sshCommand'' || :"
[command]/usr/bin/git config --local --name-only --get-regexp http\.https\:\/\/github\.com\/\.extraheader
http.https://github.com/.extraheader
[command]/usr/bin/git config --local --unset-all http.https://github.com/.extraheader
[command]/usr/bin/git submodule foreach --recursive sh -c "git config --local --name-only --get-regexp ''http\.https\:\/\/github\.com\/\.extraheader'' && git config --local --unset-all ''http.https://github.com/.extraheader'' || :"
[command]/usr/bin/git config --local --name-only --get-regexp ^includeIf\.gitdir:
[command]/usr/bin/git submodule foreach --recursive git config --local --show-origin --name-only --get-regexp remote.origin.url
Cleaning up orphan processes
##[warning]Node.js 20 is deprecated. The following actions target Node.js 20 but are being forced to run on Node.js 24: actions/checkout@11d5960a326750d5838078e36cf38b85af677262, actions/setup-python@a26af69be951a213d495a4c3e4e4022e16d87065. For more information see: https://github.blog/changelog/2025-09-19-deprecation-of-node-20-on-github-actions-runners/','[command]/usr/bin/git version
git version 2.55.0
Temporarily overriding HOME=''/home/runner/work/_temp/d5ff347c-db68-4bcc-82c0-78645b18f20b'' before making global git config changes
Adding repository directory to the temporary git global config as a safe directory
[command]/usr/bin/git config --global --add safe.directory /home/runner/work/k8s-snap/k8s-snap
[command]/usr/bin/git config --local --name-only --get-regexp core\.sshCommand
[command]/usr/bin/git submodule foreach --recursive sh -c "git config --local --name-only --get-regexp ''core\.sshCommand'' && git config --local --unset-all ''core.sshCommand'' || :"
[command]/usr/bin/git config --local --name-only --get-regexp http\.https\:\/\/github\.com\/\.extraheader
http.https://github.com/.extraheader
[command]/usr/bin/git config --local --unset-all http.https://github.com/.extraheader
[command]/usr/bin/git submodule foreach --recursive sh -c "git config --local --name-only --get-regexp ''http\.https\:\/\/github\.com\/\.extraheader'' && git config --local --unset-all ''http.https://github.com/.extraheader'' || :"
[command]/usr/bin/git config --local --name-only --get-regexp ^includeIf\.gitdir:
[command]/usr/bin/git submodule foreach --recursive git config --local --show-origin --name-only --get-regexp remote.origin.url
Cleaning up orphan processes
##[warning]Node.js 20 is deprecated. The following actions target Node.js 20 but are being forced to run on Node.js 24: actions/checkout@11d5960a326750d5838078e36cf38b85af677262, actions/setup-python@a26af69be951a213d495a4c3e4e4022e16d87065. For more information see: https://github.blog/changelog/2025-09-19-deprecation-of-node-20-on-github-actions-runners/',116385933789,1,1,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('1324285982bc353d','File "<workspace>/tests/integration/tests/test_loadbalancer_bgp.py", line <n>, in test_loadbalancer_bgp_bfd_session
File "<workspace>/tests/integration/.tox/integration/lib/python3.<n>/site-packages/tenacity/__init__.py", line <n>, in __call__
result = fn(*args, **kwargs)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in _exec
raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''[{"multihop":false,"peer":"<ip>","local":"<ip>","vrf":"default","interface":"eth0","id":1409148232,"remote-id":0,"passive-mode":false,"status":"down","downtime":306,"diagnostic":"ok","remote-diagnostic":"ok","receive-interval":300,"transmit-interval":300,"echo-receive-interval":50,"echo-transmit-interval":0,"detect-multiplier":3,"remote-receive-interval":1000,"remote-transmit-interval":1000,"remote-echo-receive-interval":0,"remote-detect-multiplier":3}]\n'' stderr=''''','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_loadbalancer_bgp.py", line 567, in test_loadbalancer_bgp_bfd_session
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 553, in __call__
    result = fn(*args, **kwargs)
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 182, in _exec
    raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''[{"multihop":false,"peer":"10.203.12.54","local":"10.203.12.232","vrf":"default","interface":"eth0","id":1409148232,"remote-id":0,"passive-mode":false,"status":"down","downtime":306,"diagnostic":"ok","remote-diagnostic":"ok","receive-interval":300,"transmit-interval":300,"echo-receive-interval":50,"echo-transmit-interval":0,"detect-multiplier":3,"remote-receive-interval":1000,"remote-transmit-interval":1000,"remote-echo-receive-interval":0,"remote-detect-multiplier":3}]\n'' stderr=''''',138478592443,3,3,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('170c68613040961c','File "<workspace>/tests/integration/tests/test_clustering_race.py", line <n>, in test_wrong_token_race
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s join-cluster <redacted>'']'' returned non-zero exit status 1.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_clustering_race.py", line 16, in test_wrong_token_race
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 92, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-3-85dab2'', ''--'', ''bash'', ''-c'', ''k8s join-cluster <redacted>'']'' returned non-zero exit status 1.',138873471686,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('1876eb4438ae5539','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_downgrades_with_rollback
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel 1.34-classic/stable --classic'']'' returned non-zero exit status 1.','File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 291, in test_version_downgrades_with_rollback
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 88, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-eb0b76'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel 1.34-classic/stable --classic'']'' returned non-zero exit status 1.',116386405428,2,2,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('1b353994352e5e1c','File "<workspace>/tests/integration/tests/test_clustering.py", line <n>, in test_cert_refresh
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_clustering.py", line 590, in test_cert_refresh
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873381530,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('238e8243f76ddc60','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_upgrades
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel 1.36-classic/candidate --classic --amend'']'' returned non-zero exit status 1.
stderr: error: unable to contact snap store','File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 133, in test_version_upgrades
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 87, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-3257a3'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel 1.36-classic/candidate --classic --amend'']'' returned non-zero exit status 1.
stderr: error: unable to contact snap store',115063250347,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('246a336046ca2970','File "<workspace>/tests/integration/tests/test_loadbalancer_bgp.py", line <n>, in test_loadbalancer_bgp_bfd_session
File "<workspace>/tests/integration/.tox/integration/lib/python3.<n>/site-packages/tenacity/__init__.py", line <n>, in __call__
result = fn(*args, **kwargs)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in _exec
raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''[\n {\n "multihop":false,\n "peer":"<ip>",\n "local":"<ip>",\n "vrf":"default",\n "interface":"eth0",\n "id":900450363,\n "remote-id":0,\n "passive-mode":false,\n "status":"down",\n "downtime":296,\n "diagnostic":"ok",\n "remote-diagnostic":"ok",\n "receive-interval":300,\n "transmit-interval":300,\n "echo-receive-interval":50,\n "echo-transmit-interval":0,\n "detect-multiplier":3,\n "remote-receive-interval":1000,\n "remote-transmit-interval":1000,\n "remote-echo-receive-interval":0,\n "remote-detect-multiplier":3,\n "rtt-min":0,\n "rtt-avg":0,\n "rtt-max":0\n }\n]\n'' stderr=''''','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_loadbalancer_bgp.py", line 567, in test_loadbalancer_bgp_bfd_session
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 553, in __call__
    result = fn(*args, **kwargs)
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 182, in _exec
    raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''[\n  {\n    "multihop":false,\n    "peer":"10.107.83.86",\n    "local":"10.107.83.117",\n    "vrf":"default",\n    "interface":"eth0",\n    "id":900450363,\n    "remote-id":0,\n    "passive-mode":false,\n    "status":"down",\n    "downtime":296,\n    "diagnostic":"ok",\n    "remote-diagnostic":"ok",\n    "receive-interval":300,\n    "transmit-interval":300,\n    "echo-receive-interval":50,\n    "echo-transmit-interval":0,\n    "detect-multiplier":3,\n    "remote-receive-interval":1000,\n    "remote-transmit-interval":1000,\n    "remote-echo-receive-interval":0,\n    "remote-detect-multiplier":3,\n    "rtt-min":0,\n    "rtt-avg":0,\n    "rtt-max":0\n  }\n]\n'' stderr=''''',138478743427,3,3,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('257f79da332b464b','File "<workspace> line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.12/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''tar xzvf /tmp/registry_v2.8.3_linux_arm64.tar.gz -C /bin/ registry'']'' returned non-zero exit status 2.','  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 87, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-1-5e3f47-registry'', ''--'', ''bash'', ''-c'', ''tar xzvf /tmp/registry_v2.8.3_linux_arm64.tar.gz -C /bin/ registry'']'' returned non-zero exit status 2.',116172538016,1,1,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('2807cefe257bd4ca','File "<workspace>/tests/integration/tests/test_node_availability_zone.py", line <n>, in test_node_availability_zone
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s join-cluster <redacted>'']'' returned non-zero exit status 1.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_node_availability_zone.py", line 67, in test_node_availability_zone
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 88, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-4-1a7f08'', ''--'', ''bash'', ''-c'', ''k8s join-cluster <redacted>'']'' returned non-zero exit status 1.',117539079124,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('2860635ab44b8e63','File "<workspace> line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.12/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''multipass'', ''exec'', ''<instance>'', ''--'', ''sudo'', ''bash'', ''-c'', ''hostname'']'' returned non-zero exit status 2.','  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 87, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''multipass'', ''exec'', ''k8s-integration-3-827a58'', ''--'', ''sudo'', ''bash'', ''-c'', ''hostname'']'' returned non-zero exit status 2.',116386139293,1,1,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('2968f86e61478acc','File "<workspace>/tests/integration/tests/test_containerd.py", line <n>, in test_containerd
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''/snap/k8s/current/bin/ctr -n k8s.io image import /tmp/nginx-export.tar'']'' returned non-zero exit status 1.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_containerd.py", line 62, in test_containerd
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 87, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-c75fa5'', ''--'', ''bash'', ''-c'', ''/snap/k8s/current/bin/ctr -n k8s.io image import /tmp/nginx-export.tar'']'' returned non-zero exit status 1.',115606486593,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('2be89bfd2b409c9c','##[error]Process completed with exit code 2.','##[error]Process completed with exit code 2.',115606587247,1,1,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('2d7b7be43282962c','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_upgrades
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel latest/edge/classic --classic --amend'']'' returned non-zero exit status 1.','File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 133, in test_version_upgrades
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 87, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-3-8214f2'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel latest/edge/classic --classic --amend'']'' returned non-zero exit status 1.',115063247952,2,2,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('2ddc73e81db98d31','File "<workspace>/tests/integration/tests/test_external_certificates.py", line <n>, in test_partial_refresh
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s join-cluster <redacted> --file -'']'' returned non-zero exit status 1.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_external_certificates.py", line 529, in test_partial_refresh
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 92, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-3-932988'', ''--'', ''bash'', ''-c'', ''k8s join-cluster <redacted> --file -'']'' returned non-zero exit status 1.',138873383971,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('30310dd88ce5a86b','File "<workspace>/tests/integration/tests/test_loadbalancer_bgp.py", line <n>, in test_loadbalancer_bgp_frr_k8s_bfd_lifecycle
File "<workspace>/tests/integration/.tox/integration/lib/python3.<n>/site-packages/tenacity/__init__.py", line <n>, in __call__
result = fn(*args, **kwargs)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in _exec
assert self._condition(resp), "Failed to meet condition"
AssertionError: Failed to meet condition','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_loadbalancer_bgp.py", line 423, in test_loadbalancer_bgp_frr_k8s_bfd_lifecycle
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 382, in __call__
    result = fn(*args, **kwargs)
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 150, in _exec
    assert self._condition(resp), "Failed to meet condition"
AssertionError: Failed to meet condition',139595698123,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('30f9c0739d5c01a3','File "<workspace> line <n>, in __call__
result = fn(*args, **kwargs)
File "<workspace> line <n>, in _exec
assert self._condition(resp), "Failed to meet condition"
AssertionError: Failed to meet condition','  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 382, in __call__
    result = fn(*args, **kwargs)
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 133, in _exec
    assert self._condition(resp), "Failed to meet condition"
AssertionError: Failed to meet condition',116386234043,1,1,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('31bad0ec48a537c6','File "<workspace>/tests/integration/tests/test_external_certificates.py", line <n>, in test_vault_certificates
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s kubectl apply -f -'']'' returned non-zero exit status 1.
stderr: error: error validating "STDIN": error validating data: failed to download openapi: Get "https://<ip>:6443/openapi/v2?timeout=32s": dial tcp <ip>:6443: connect: connection refused; if you choose to ignore these errors, turn validation off with --validate=false','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_external_certificates.py", line 451, in test_vault_certificates
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 87, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-034948'', ''--'', ''bash'', ''-c'', ''k8s kubectl apply -f -'']'' returned non-zero exit status 1.
stderr: error: error validating "STDIN": error validating data: failed to download openapi: Get "https://127.0.0.1:6443/openapi/v2?timeout=32s": dial tcp 127.0.0.1:6443: connect: connection refused; if you choose to ignore these errors, turn validation off with --validate=false',117539067980,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('338a064e4326070e','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_downgrades_with_rollback
util.check_service_restarts(instance)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in check_service_restarts
not violations
AssertionError: Services have restarted more than 0 time(s): k8sd (<n> restarts)','  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 263, in test_version_downgrades_with_rollback
    util.check_service_restarts(instance)
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 1296, in check_service_restarts
    not violations
AssertionError: Services have restarted more than 0 time(s): k8sd (1 restarts)',117828200366,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('35868fe40d79058d','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_upgrades
util.check_snap_services_ready(instance)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in check_snap_services_ready
service_status[service] == "active"
AssertionError: Service kubelet should be active, but it is inactive','  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 106, in test_version_upgrades
    util.check_snap_services_ready(instance)
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 1104, in check_snap_services_ready
    service_status[service] == "active"
AssertionError: Service kubelet should be active, but it is inactive',117828258388,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('35f73fbfa626fe68','File "<workspace>/tests/integration/tests/test_loadbalancer.py", line <n>, in test_loadbalancer_bgp_multi_peer_annotation
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s x-wait-for network --timeout 20m'']'' returned non-zero exit status 1.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_loadbalancer.py", line 263, in test_loadbalancer_bgp_multi_peer_annotation
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 92, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-f10ffd'', ''--'', ''bash'', ''-c'', ''k8s x-wait-for network --timeout 20m'']'' returned non-zero exit status 1.',138873386402,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('36be75d243c93b39','File "<workspace> line <n>, in test_version_upgrades
util.check_service_logs_for_panics(instance)
File "<workspace> line <n>, in check_service_logs_for_panics
assert False, "Panic/segfault traces found in service logs:\n" + "\n".join(
AssertionError: Panic/segfault traces found in service logs:','  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 138, in test_version_upgrades
    util.check_service_logs_for_panics(instance)
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 1509, in check_service_logs_for_panics
    assert False, "Panic/segfault traces found in service logs:\n" + "\n".join(
AssertionError: Panic/segfault traces found in service logs:',116172507965,1,1,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('3a64943759434bc6','File "<workspace>/tests/integration/tests/test_control_plane_taints.py", line <n>, in test_control_plane_taints
assert len(nodes) == 1, "Should have found one node in 30 sec"
AssertionError: Should have found one node in 30 sec','  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_control_plane_taints.py", line 27, in test_control_plane_taints
    assert len(nodes) == 1, "Should have found one node in 30 sec"
AssertionError: Should have found one node in 30 sec',138873382369,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('3c977e4dae1d062b','File "<workspace>/tests/integration/tests/test_dns.py", line <n>, in test_dns_cluster_dns_propagates_to_late_joiners
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_dns.py", line 182, in test_dns_cluster_dns_propagates_to_late_joiners
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873383629,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('3d989ad5fdd1cd63','File "<workspace>/tests/integration/tests/test_dns.py", line <n>, in test_dns
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_dns.py", line 17, in test_dns
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873383645,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('3ecb92cd08bfbfba','File "<workspace>/tests/integration/tests/test_loadbalancer_bgp.py", line <n>, in test_loadbalancer_bgp_bfd_session
File "<workspace>/tests/integration/.tox/integration/lib/python3.<n>/site-packages/tenacity/__init__.py", line <n>, in __call__
result = fn(*args, **kwargs)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in _exec
raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''[{"multihop":false,"peer":"<ip>","local":"<ip>","vrf":"default","interface":"eth0","id":2806723574,"remote-id":0,"passive-mode":false,"status":"down","downtime":299,"diagnostic":"ok","remote-diagnostic":"ok","receive-interval":300,"transmit-interval":300,"echo-receive-interval":50,"echo-transmit-interval":0,"detect-multiplier":3,"remote-receive-interval":1000,"remote-transmit-interval":1000,"remote-echo-receive-interval":0,"remote-detect-multiplier":3}]\n'' stderr=''''','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_loadbalancer_bgp.py", line 567, in test_loadbalancer_bgp_bfd_session
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 553, in __call__
    result = fn(*args, **kwargs)
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 182, in _exec
    raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''[{"multihop":false,"peer":"10.108.190.62","local":"10.108.190.236","vrf":"default","interface":"eth0","id":2806723574,"remote-id":0,"passive-mode":false,"status":"down","downtime":299,"diagnostic":"ok","remote-diagnostic":"ok","receive-interval":300,"transmit-interval":300,"echo-receive-interval":50,"echo-transmit-interval":0,"detect-multiplier":3,"remote-receive-interval":1000,"remote-transmit-interval":1000,"remote-echo-receive-interval":0,"remote-detect-multiplier":3}]\n'' stderr=''''',138478964121,3,3,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('3edf2fe7bc127e88','File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s bootstrap'']'' returned non-zero exit status 1.','  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 94, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-0616d8'', ''--'', ''bash'', ''-c'', ''k8s bootstrap'']'' returned non-zero exit status 1.',138109994524,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('3f67d1d6ddf0b4c6','File "<workspace> line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.12/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel latest/edge/classic --classic --amend'']'' returned non-zero exit status 1.','  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 87, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-3-8214f2'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel latest/edge/classic --classic --amend'']'' returned non-zero exit status 1.',115063247952,1,1,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('40a71c1cc7cfb11b','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_downgrades_with_rollback
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel latest/edge/classic --classic'']'' returned non-zero exit status 1.
stderr: error: unable to contact snap store','File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 251, in test_version_downgrades_with_rollback
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 88, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-f32637'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel latest/edge/classic --classic'']'' returned non-zero exit status 1.
stderr: error: unable to contact snap store',115063241749,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('41a56805a0e2d851','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_upgrades
File "<workspace>/tests/integration/.tox/integration/lib/python3.<n>/site-packages/tenacity/__init__.py", line <n>, in __call__
result = fn(*args, **kwargs)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in _exec
raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=<output> stderr=<output>','File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 142, in test_version_upgrades
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 553, in __call__
    result = fn(*args, **kwargs)
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 182, in _exec
    raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''{\n    "apiVersion": "v1",\n    "items": [\n        {\n            "apiVersion": "v1",\n            "kind": "Pod",\n            "metadata": {\n                "annotations": {\n                    "kubectl.kubernetes.io/default-container": "cilium-agent",\n                    "kubectl.kubernetes.io/restartedAt": "2026-12-01T04:26:45Z"\n                },\n                "creationTimestamp": "2026-12-01T04:34:03Z",\n                "generateName": "cilium-",\n                "generation": 1,\n                ...[truncated 425820 chars]...feab:8c6a"\n                    }\n                ],\n                "observedGeneration": 1,\n                "phase": "Running",\n                "podIP": "10.1.1.70",\n                "podIPs": [\n                    {\n                        "ip": "10.1.1.70"\n                    }\n                ],\n                "qosClass": "Burstable",\n                "startTime": "2026-12-01T04:26:51Z"\n            }\n        }\n    ],\n    "kind": "List",\n    "metadata": {\n        "resourceVersion": ""\n    }\n}\n'' stderr=''''',142283411225,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('462cdded92e7dfaf','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_downgrades_with_rollback
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel 1.33-classic/stable --classic'']'' returned non-zero exit status 1.
stderr: error: unable to contact snap store','File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 291, in test_version_downgrades_with_rollback
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 88, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-4-bf60f3'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel 1.33-classic/stable --classic'']'' returned non-zero exit status 1.
stderr: error: unable to contact snap store',115063217543,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('48188aba0f2b3176','##[error]Failed after 5 attempts','##[error]Failed after 5 attempts',116386208355,1,1,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('48953aa3948b65e4','File "<workspace> line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.12/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel 1.33-classic/stable --classic'']'' returned non-zero exit status 1.','  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 88, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-4-bf60f3'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel 1.33-classic/stable --classic'']'' returned non-zero exit status 1.',115063217543,1,1,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('493c2cab7d5d0deb','File "<workspace>/tests/integration/tests/test_cleanup.py", line <n>, in test_containerd_base_dir_cli_flag
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s join-cluster <redacted> --containerd-base-dir /home/ubuntu'']'' returned non-zero exit status 1.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_cleanup.py", line 140, in test_containerd_base_dir_cli_flag
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 92, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-3-165890'', ''--'', ''bash'', ''-c'', ''k8s join-cluster <redacted> --containerd-base-dir /home/ubuntu'']'' returned non-zero exit status 1.',138873379087,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('4965adefc632d5ea','File "<workspace>/tests/integration/tests/test_dns.py", line <n>, in test_dns_ha_rebalancing
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_dns.py", line 91, in test_dns_ha_rebalancing
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873383812,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('4bc5285287e6aeae','File "<workspace>/tests/integration/tests/test_loadbalancer.py", line <n>, in test_loadbalancer_ipv4
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s x-wait-for network --timeout 20m'']'' returned non-zero exit status 1.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_loadbalancer.py", line 29, in test_loadbalancer_ipv4
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 92, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-88295e'', ''--'', ''bash'', ''-c'', ''k8s x-wait-for network --timeout 20m'']'' returned non-zero exit status 1.',138873385855,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('4db1fda263e61c48','File "<workspace>/tests/integration/tests/test_networking.py", line <n>, in test_with_fan_networking
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_networking.py", line 401, in test_with_fan_networking
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873388588,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('4de0d2421d8a2163','File "<workspace>/tests/integration/tests/test_config_propagation.py", line <n>, in test_config_propagation
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s join-cluster <redacted>'']'' returned non-zero exit status 1.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_config_propagation.py", line 25, in test_config_propagation
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 92, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-3-883b12'', ''--'', ''bash'', ''-c'', ''k8s join-cluster <redacted>'']'' returned non-zero exit status 1.',138873381828,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('52128313cf55b073','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_downgrades_with_rollback
File "<workspace>/tests/integration/.tox/integration/lib/python3.<n>/site-packages/tenacity/__init__.py", line <n>, in __call__
result = fn(*args, **kwargs)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in _exec
raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=<output> stderr=<output>','File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 280, in test_version_downgrades_with_rollback
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 382, in __call__
    result = fn(*args, **kwargs)
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 175, in _exec
    raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''{\n    "apiVersion": "v1",\n    "items": [\n        {\n            "apiVersion": "v1",\n            "kind": "Pod",\n            "metadata": {\n                "annotations": {\n                    "kubectl.kubernetes.io/default-container": "cilium-agent",\n                    "kubectl.kubernetes.io/restartedAt": "2026-11-26T03:38:27Z"\n                },\n                "creationTimestamp": "2026-11-26T03:41:07Z",\n                "generateName": "cilium-",\n                "generation": 1,\n                ...[truncated 344078 chars]...:fecd:ef4"\n                    }\n                ],\n                "observedGeneration": 1,\n                "phase": "Running",\n                "podIP": "10.1.0.52",\n                "podIPs": [\n                    {\n                        "ip": "10.1.0.52"\n                    }\n                ],\n                "qosClass": "Burstable",\n                "startTime": "2026-11-26T03:40:50Z"\n            }\n        }\n    ],\n    "kind": "List",\n    "metadata": {\n        "resourceVersion": ""\n    }\n}\n'' stderr=''''',139595634409,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('52b477a901821adc','File "<workspace> line <n>, in test_version_upgrades
util.check_service_restarts(instance)
File "<workspace> line <n>, in check_service_restarts
not violations
AssertionError: Services have restarted more than 0 time(s): kubelet (<n> restarts)','  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 107, in test_version_upgrades
    util.check_service_restarts(instance)
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 1152, in check_service_restarts
    not violations
AssertionError: Services have restarted more than 0 time(s): kubelet (2 restarts)',116386237871,1,1,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('53e161f93a3b80b6','Command ''make -f Makefile linkcheck'' returned non-zero exit status 2.','Command ''make -f Makefile linkcheck'' returned non-zero exit status 2.',116385943967,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('555bda53c89e0e82','File "<workspace> line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.12/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''/snap/k8s/current/bin/ctr -n k8s.io image import /tmp/nginx-export.tar'']'' returned non-zero exit status 1.','  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 87, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-c75fa5'', ''--'', ''bash'', ''-c'', ''/snap/k8s/current/bin/ctr -n k8s.io image import /tmp/nginx-export.tar'']'' returned non-zero exit status 1.',115606486593,1,1,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('57a5fae672fe669b','File "<workspace>/tests/integration/tests/test_snap_services.py", line <n>, in test_snap_services
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_snap_services.py", line 27, in test_snap_services
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873390406,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('5b0cad224c7cf13b','File "<workspace>/tests/integration/tests/test_dns.py", line <n>, in test_dns_ha_rebalancing
File "<workspace>/tests/integration/.tox/integration/lib/python3.<n>/site-packages/tenacity/__init__.py", line <n>, in __call__
result = fn(*args, **kwargs)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in _exec
raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=<output> stderr=<output>','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_dns.py", line 139, in test_dns_ha_rebalancing
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 382, in __call__
    result = fn(*args, **kwargs)
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 176, in _exec
    raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout="''k8s-integration-2-a93c35 k8s-integration-2-a93c35''" stderr=''''',137406524500,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('5b5c2cbae0e47b04','File "<workspace>/tests/integration/tests/test_loadbalancer_bgp.py", line <n>, in test_loadbalancer_bgp_bfd_session
File "<workspace>/tests/integration/.tox/integration/lib/python3.<n>/site-packages/tenacity/__init__.py", line <n>, in __call__
result = fn(*args, **kwargs)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in _exec
raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''[\n {\n "multihop":false,\n "peer":"<ip>",\n "local":"<ip>",\n "vrf":"default",\n "interface":"eth0",\n "id":1512088935,\n "remote-id":0,\n "passive-mode":false,\n "log-session-changes":false,\n "status":"down",\n "downtime":302,\n "diagnostic":"ok",\n "remote-diagnostic":"ok",\n "type":"dynamic",\n "receive-interval":300,\n "transmit-interval":300,\n "echo-receive-interval":50,\n "echo-transmit-interval":0,\n "detect-multiplier":3,\n "remote-receive-interval":1000,\n "remote-transmit-interval":1000,\n "remote-echo-receive-interval":0,\n "remote-detect-multiplier":3,\n "rtt-min":0,\n "rtt-avg":0,\n "rtt-max":0\n }\n]\n'' stderr=''''','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_loadbalancer_bgp.py", line 567, in test_loadbalancer_bgp_bfd_session
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 553, in __call__
    result = fn(*args, **kwargs)
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 182, in _exec
    raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''[\n  {\n    "multihop":false,\n    "peer":"10.38.38.216",\n    "local":"10.38.38.170",\n    "vrf":"default",\n    "interface":"eth0",\n    "id":1512088935,\n    "remote-id":0,\n    "passive-mode":false,\n    "log-session-changes":false,\n    "status":"down",\n    "downtime":302,\n    "diagnostic":"ok",\n    "remote-diagnostic":"ok",\n    "type":"dynamic",\n    "receive-interval":300,\n    "transmit-interval":300,\n    "echo-receive-interval":50,\n    "echo-transmit-interval":0,\n    "detect-multiplier":3,\n    "remote-receive-interval":1000,\n    "remote-transmit-interval":1000,\n    "remote-echo-receive-interval":0,\n    "remote-detect-multiplier":3,\n    "rtt-min":0,\n    "rtt-avg":0,\n    "rtt-max":0\n  }\n]\n'' stderr=''''',138478912430,3,3,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('5dbf53faff6a3521','File "<workspace> line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.12/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel 1.36-classic/candidate --classic --amend'']'' returned non-zero exit status 1.','  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 87, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-3257a3'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel 1.36-classic/candidate --classic --amend'']'' returned non-zero exit status 1.',115063250347,1,1,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('5e476d777c28673b','File "<workspace>/tests/integration/tests/test_node_availability_zone.py", line <n>, in test_node_availability_zone
File "<workspace>/tests/integration/.tox/integration/lib/python3.<n>/site-packages/tenacity/__init__.py", line <n>, in __call__
result = fn(*args, **kwargs)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in _exec
raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=<output> stderr=<output>','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_node_availability_zone.py", line 113, in test_node_availability_zone
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 382, in __call__
    result = fn(*args, **kwargs)
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 176, in _exec
    raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''0'' stderr=''''',139595685391,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('611cf5b67506e5cf','File "<workspace> line <n>, in test_cncf_conformance
assert failed_tests == 0, f"{failed_tests} tests failed"
AssertionError: 4 tests failed','  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_cncf_conformance.py", line 47, in test_cncf_conformance
    assert failed_tests == 0, f"{failed_tests} tests failed"
AssertionError: 4 tests failed',116386063634,1,1,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('61f4723c5bc89911','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_upgrades
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel 1.36-classic/candidate --classic --amend'']'' returned non-zero exit status 1.','File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 133, in test_version_upgrades
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 87, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-3257a3'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel 1.36-classic/candidate --classic --amend'']'' returned non-zero exit status 1.',115063250347,2,2,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('625ed3afafaceeaa','File "<workspace> line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 401, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',115606540841,1,1,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('62abb93c0ae8d7f7','File "<workspace>/tests/integration/tests/test_networking.py", line <n>, in test_ipv6_only_on_dualstack_infra
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s join-cluster <redacted> --address ::/0'']'' returned non-zero exit status 1.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_networking.py", line 135, in test_ipv6_only_on_dualstack_infra
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 92, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-3-873ed1'', ''--'', ''bash'', ''-c'', ''k8s join-cluster <redacted> --address ::/0'']'' returned non-zero exit status 1.',138873387991,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('6499c2f11365ee64','File "<workspace> line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.12/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel 1.32-classic/stable --classic'']'' returned non-zero exit status 1.','  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 87, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-799ea1'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel 1.32-classic/stable --classic'']'' returned non-zero exit status 1.',116386315726,1,1,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('66adee858b167618','File "<workspace> line <n>, in test_gateway
assert gateway_ip, "No Gateway IP found."
AssertionError: No Gateway IP found.','  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_gateway.py", line 130, in test_gateway
    assert gateway_ip, "No Gateway IP found."
AssertionError: No Gateway IP found.',115606519544,1,1,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('66c60ea44e81ccf8','File "<workspace>/tests/integration/tests/test_loadbalancer.py", line <n>, in test_loadbalancer_bgp_single_peer
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s x-wait-for network --timeout 20m'']'' returned non-zero exit status 1.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_loadbalancer.py", line 184, in test_loadbalancer_bgp_single_peer
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 92, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-de3d70'', ''--'', ''bash'', ''-c'', ''k8s x-wait-for network --timeout 20m'']'' returned non-zero exit status 1.',138873386309,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('67e65089337e0c18','File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''tar xzvf /tmp/registry_v2.8.3_linux_amd64.tar.gz -C /bin/ registry'']'' returned non-zero exit status 2.','  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 93, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-1-0a857e-registry'', ''--'', ''bash'', ''-c'', ''tar xzvf /tmp/registry_v2.8.3_linux_amd64.tar.gz -C /bin/ registry'']'' returned non-zero exit status 2.',138873854138,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('6c38f6786d8e8c0e','File "<workspace>/tests/integration/tests/test_gateway.py", line <n>, in test_gateway
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_gateway.py", line 85, in test_gateway
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873385974,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('6e8cb1c05407ad2f','File "<workspace>/tests/integration/tests/test_networking.py", line <n>, in test_dual_nic
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_networking.py", line 312, in test_dual_nic
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873388434,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('7182be53fd6c8293','File "<workspace> line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.12/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel latest/edge/classic --classic'']'' returned non-zero exit status 1.','  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 87, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-4-6811fe'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel latest/edge/classic --classic'']'' returned non-zero exit status 1.',115063228415,1,1,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('7296136bc38d37ff','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_upgrades
util.check_service_restarts(instance)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in check_service_restarts
not violations
AssertionError: Services have restarted more than 0 time(s): kubelet (<n> restarts)','  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 137, in test_version_upgrades
    util.check_service_restarts(instance)
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 1453, in check_service_restarts
    not violations
AssertionError: Services have restarted more than 0 time(s): kubelet (2 restarts)',116386356369,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('73918cee14d0ded0','File "<workspace>/tests/integration/tests/test_smoke.py", line <n>, in test_smoke
File "<workspace>/tests/integration/.tox/integration/lib/python3.<n>/site-packages/tenacity/__init__.py", line <n>, in __call__
result = fn(*args, **kwargs)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in _exec
assert self._condition(resp), "Failed to meet condition"
AssertionError: Failed to meet condition','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_smoke.py", line 144, in test_smoke
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 382, in __call__
    result = fn(*args, **kwargs)
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 159, in _exec
    assert self._condition(resp), "Failed to meet condition"
AssertionError: Failed to meet condition',137406433705,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('73cf55cac38adedf','File "<workspace>/tests/integration/tests/test_node_availability_zone.py", line <n>, in test_node_availability_zone
File "<workspace>/tests/integration/.tox/integration/lib/python3.<n>/site-packages/tenacity/__init__.py", line <n>, in __call__
result = fn(*args, **kwargs)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in _exec
assert self._condition(resp), "Failed to meet condition"
AssertionError: Failed to meet condition','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_node_availability_zone.py", line 113, in test_node_availability_zone
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 382, in __call__
    result = fn(*args, **kwargs)
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 133, in _exec
    assert self._condition(resp), "Failed to meet condition"
AssertionError: Failed to meet condition',116386267312,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('744894a2fd3c5e2c','File "<workspace>/tests/integration/tests/test_restart.py", line <n>, in test_restart
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''multipass'', ''exec'', ''<instance>'', ''--'', ''sudo'', ''bash'', ''-c'', ''hostname'']'' returned non-zero exit status 2.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_restart.py", line 55, in test_restart
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 87, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''multipass'', ''exec'', ''k8s-integration-3-827a58'', ''--'', ''sudo'', ''bash'', ''-c'', ''hostname'']'' returned non-zero exit status 2.',116386139293,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('750c72b1432f00b1','File "<workspace>/tests/integration/tests/test_external_certificates.py", line <n>, in test_vault_intermediate_ca
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s join-cluster <redacted>'']'' returned non-zero exit status 1.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_external_certificates.py", line 243, in test_vault_intermediate_ca
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 92, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-3-c46c8b'', ''--'', ''bash'', ''-c'', ''k8s join-cluster <redacted>'']'' returned non-zero exit status 1.',138873383715,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('753ae9e6b747fa57','##[error]Failed to CreateArtifact: Failed to make request after 5 attempts: Request timeout: /twirp/github.actions.results.api.v1.ArtifactService/CreateArtifact','##[error]Failed to CreateArtifact: Failed to make request after 5 attempts: Request timeout: /twirp/github.actions.results.api.v1.ArtifactService/CreateArtifact',117539051480,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('7a4b63232208221d','File "<workspace>/tests/integration/tests/test_feature_controller.py", line <n>, in test_feature_controller
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s status --wait-ready'']'' returned non-zero exit status 1.
stderr: Error: Failed to retrieve the cluster status.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_feature_controller.py", line 99, in test_feature_controller
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 92, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-96a49b'', ''--'', ''bash'', ''-c'', ''k8s status --wait-ready'']'' returned non-zero exit status 1.
stderr: Error: Failed to retrieve the cluster status.',138873384206,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('7a7d07a706e36164','File "<workspace>/tests/integration/tests/test_bootstrap.py", line <n>, in test_microk8s_installed
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''snap install microk8s --classic'']'' returned non-zero exit status 1.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_bootstrap.py", line 15, in test_microk8s_installed
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 88, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-57b8b5'', ''--'', ''bash'', ''-c'', ''snap install microk8s --classic'']'' returned non-zero exit status 1.',118377267415,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('7c4a0bbf6eec3050','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_downgrades_with_rollback
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''hostname'']'' returned non-zero exit status 255.','File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 294, in test_version_downgrades_with_rollback
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 88, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-3-6257a9'', ''--'', ''bash'', ''-c'', ''hostname'']'' returned non-zero exit status 255.',115063197866,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('7ccb62d90e0b2937','File "<workspace>/tests/integration/tests/test_external_certificates.py", line <n>, in test_vault_certificates
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s join-cluster <redacted> --file -'']'' returned non-zero exit status 1.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_external_certificates.py", line 358, in test_vault_certificates
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 92, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-3-1b6032'', ''--'', ''bash'', ''-c'', ''k8s join-cluster <redacted> --file -'']'' returned non-zero exit status 1.',138873383879,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('7d6a50cfd6936b87','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_downgrades_with_rollback
File "<workspace>/tests/integration/.tox/integration/lib/python3.<n>/site-packages/tenacity/__init__.py", line <n>, in __call__
result = fn(*args, **kwargs)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in _exec
assert self._condition(resp), "Failed to meet condition"
AssertionError: Failed to meet condition','File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 309, in test_version_downgrades_with_rollback
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 382, in __call__
    result = fn(*args, **kwargs)
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 133, in _exec
    assert self._condition(resp), "Failed to meet condition"
AssertionError: Failed to meet condition',115606549573,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('7e48f01ec3fcb24a','File "<workspace>/tests/integration/tests/test_ingress.py", line <n>, in test_ingress
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_ingress.py", line 85, in test_ingress
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873385849,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('821695e3c5d3ff05','File "<workspace>/tests/integration/tests/test_loadbalancer_bgp.py", line <n>, in test_loadbalancer_bgp_frr_k8s_bfd_lifecycle
File "<workspace>/tests/integration/.tox/integration/lib/python3.<n>/site-packages/tenacity/__init__.py", line <n>, in __call__
result = fn(*args, **kwargs)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in _exec
raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=<output> stderr=<output>','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_loadbalancer_bgp.py", line 403, in test_loadbalancer_bgp_frr_k8s_bfd_lifecycle
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 553, in __call__
    result = fn(*args, **kwargs)
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 182, in _exec
    raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''{\n    "apiVersion": "v1",\n    "items": [],\n    "kind": "List",\n    "metadata": {\n        "resourceVersion": ""\n    }\n}\n'' stderr=''''',138478961284,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('85c475198318f337','File "<workspace>/tests/integration/tests/test_clustering.py", line <n>, in test_join_cp_with_duplicate_name_rejected
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_clustering.py", line 645, in test_join_cp_with_duplicate_name_rejected
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873381572,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('86320dba2e89666c','File "<workspace> line <n>, in test_version_downgrades_with_rollback
util.check_service_restarts(instance)
File "<workspace> line <n>, in check_service_restarts
not violations
AssertionError: Services have restarted more than 0 time(s): kubelet (<n> restarts)','  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 257, in test_version_downgrades_with_rollback
    util.check_service_restarts(instance)
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 1280, in check_service_restarts
    not violations
AssertionError: Services have restarted more than 0 time(s): kubelet (2 restarts)',116172512657,1,1,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('87a44a4fd47abd03','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_downgrades_with_rollback
File "<workspace>/tests/integration/.tox/integration/lib/python3.<n>/site-packages/tenacity/__init__.py", line <n>, in __call__
result = fn(*args, **kwargs)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in _exec
raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''{\n "apiVersion": "v1",\n "items": [\n {\n "apiVersion": "v1",\n "kind": "Pod",\n "metadata": {\n "annotations": {\n "kubectl.kubernetes.io/default-container": "cilium-agent",\n "kubectl.kubernetes.io/restartedAt": "<ts>"\n },\n "creationTimestamp": "<ts>",\n "generateName": "cilium-",\n "generation": 1,\n ...[truncated 345055 chars]...fe3d:7e27"\n }\n ],\n "observedGeneration": 1,\n "phase": "Running",\n "podIP": "<ip>",\n "podIPs": [\n {\n "ip": "<ip>"\n }\n ],\n "qosClass": "Burstable",\n "startTime": "<ts>"\n }\n }\n ],\n "kind": "List",\n "metadata": {\n "resourceVersion": ""\n }\n}\n'' stderr=''''','File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 280, in test_version_downgrades_with_rollback
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 382, in __call__
    result = fn(*args, **kwargs)
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 175, in _exec
    raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''{\n    "apiVersion": "v1",\n    "items": [\n        {\n            "apiVersion": "v1",\n            "kind": "Pod",\n            "metadata": {\n                "annotations": {\n                    "kubectl.kubernetes.io/default-container": "cilium-agent",\n                    "kubectl.kubernetes.io/restartedAt": "2026-11-23T02:29:40Z"\n                },\n                "creationTimestamp": "2026-11-23T02:32:36Z",\n                "generateName": "cilium-",\n                "generation": 1,\n                ...[truncated 345055 chars]...fe3d:7e27"\n                    }\n                ],\n                "observedGeneration": 1,\n                "phase": "Running",\n                "podIP": "10.1.2.91",\n                "podIPs": [\n                    {\n                        "ip": "10.1.2.91"\n                    }\n                ],\n                "qosClass": "Burstable",\n                "startTime": "2026-11-23T02:25:50Z"\n            }\n        }\n    ],\n    "kind": "List",\n    "metadata": {\n        "resourceVersion": ""\n    }\n}\n'' stderr=''''',137406816109,3,3,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('8a8179322e40f6ad','Could not fetch URL https://pypi.org/simple/coverage/: There was a problem confirming the ssl certificate: HTTPSConnectionPool(host=''pypi.org'', port=443): Max retries exceeded with url: /simple/coverage/ (Caused by SSLError(SSLEOFError(8, ''[SSL: UNEXPECTED_EOF_WHILE_READING] EOF occurred in violation of protocol (_ssl.c:1000)''))) - skipping','Could not fetch URL https://pypi.org/simple/coverage/: There was a problem confirming the ssl certificate: HTTPSConnectionPool(host=''pypi.org'', port=443): Max retries exceeded with url: /simple/coverage/ (Caused by SSLError(SSLEOFError(8, ''[SSL: UNEXPECTED_EOF_WHILE_READING] EOF occurred in violation of protocol (_ssl.c:1000)''))) - skipping',138873114228,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('8b9dd86abcd0a895','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_downgrades_with_rollback
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel 1.32-classic/stable --classic'']'' returned non-zero exit status 1.
stderr: error: unable to contact snap store','File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 248, in test_version_downgrades_with_rollback
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 87, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-799ea1'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel 1.32-classic/stable --classic'']'' returned non-zero exit status 1.
stderr: error: unable to contact snap store',116386315726,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('8be1893d8323d48e','File "<workspace>/tests/integration/tests/test_node_taints.py", line <n>, in test_node_taints
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_node_taints.py", line 30, in test_node_taints
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873390265,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('8f26075cf61e6819','File "<workspace>/tests/integration/tests/test_clustering.py", line <n>, in test_node_removal_during_concurrent_join
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_clustering.py", line 498, in test_node_removal_during_concurrent_join
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873381423,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('8f9308537dc725f6','File "<workspace>/tests/integration/tests/test_clustering.py", line <n>, in test_join_worker_with_duplicate_name_rejected
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_clustering.py", line 698, in test_join_worker_with_duplicate_name_rejected
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873381663,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('95a428acf20c068b','File "<workspace>/tests/integration/tests/test_fips_images.py", line <n>, in test_fips_images
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_fips_images.py", line 154, in test_fips_images
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873384425,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('95e5d233b60456e1','##[error]The process ''/usr/bin/git'' failed with exit code 128','##[error]The process ''/usr/bin/git'' failed with exit code 128',139595652079,4,3,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('96e6dfc83ce1e666','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_downgrades_with_rollback
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''exec'', ''<instance>'', ''--'', ''bash'', ''-c'', ''systemctl show snap.k8s.kube-scheduler -p NRestarts'']'' returned non-zero exit status 255.','File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 262, in test_version_downgrades_with_rollback
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 100, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''exec'', ''k8s-integration-3-f912cc'', ''--'', ''bash'', ''-c'', ''systemctl show snap.k8s.kube-scheduler -p NRestarts'']'' returned non-zero exit status 255.',142283411385,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('9752a4b5da618c96','##[error]ERROR: Exception:','##[error]ERROR: Exception:',143891206240,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('98c571d67e23aed8','File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''curl -L https://github.com/distribution/distribution/releases/download/v2.8.3/registry_2.8.3_linux_amd64.tar.gz -o /tmp/registry_v2.8.3_linux_amd64.tar.gz'']'' returned non-zero exit status 56.','  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 93, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-1-a391ac-registry'', ''--'', ''bash'', ''-c'', ''curl -L https://github.com/distribution/distribution/releases/download/v2.8.3/registry_2.8.3_linux_amd64.tar.gz -o /tmp/registry_v2.8.3_linux_amd64.tar.gz'']'' returned non-zero exit status 56.',138873453296,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('9cfe97983f3a5a69','File "<workspace>/tests/integration/tests/test_cleanup.py", line <n>, in test_node_cleanup_new_containerd_path
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s join-cluster <redacted> --file -'']'' returned non-zero exit status 1.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_cleanup.py", line 75, in test_node_cleanup_new_containerd_path
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 92, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-3-f5e262'', ''--'', ''bash'', ''-c'', ''k8s join-cluster <redacted> --file -'']'' returned non-zero exit status 1.',138873379206,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('a05776bd6c3fe80a','File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''file'', ''push'', ''/tmp/core22.assert'', ''<instance>/tmp/core22.assert'']'' returned non-zero exit status 1.
stderr: Error: error receiving version packet from server: error reading packet length: 0 of 4: read unix @->/proc/self/fd/<n>/forkfile.sock: read: connection reset by peer','  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 87, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''file'', ''push'', ''/tmp/core22.assert'', ''k8s-integration-1-345c3e-registry/tmp/core22.assert'']'' returned non-zero exit status 1.
stderr: Error: error receiving version packet from server: error reading packet length: 0 of 4: read unix @->/proc/self/fd/23/forkfile.sock: read: connection reset by peer',117828162188,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('a934445a5476c39d','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_downgrades_with_rollback
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in check_snap_services_ready
raise last_error
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in check_snap_services_ready
status == "inactive"
AssertionError: Unexpected service kube-proxy is active but should be inactive','File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 261, in test_version_downgrades_with_rollback
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 1414, in check_snap_services_ready
    raise last_error
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 1399, in check_snap_services_ready
    status == "inactive"
AssertionError: Unexpected service kube-proxy is active but should be inactive',117539087978,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('a9849d4684ceb073','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_upgrades
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel latest/edge/classic --classic --amend'']'' returned non-zero exit status 1.
stderr: error: unable to contact snap store','File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 133, in test_version_upgrades
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 87, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-3-8214f2'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel latest/edge/classic --classic --amend'']'' returned non-zero exit status 1.
stderr: error: unable to contact snap store',115063247952,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('a98b9f80e69b79d2','File "<workspace>/tests/integration/tests/test_loadbalancer_bgp.py", line <n>, in test_loadbalancer_bgp_bfd_session
File "<workspace>/tests/integration/.tox/integration/lib/python3.<n>/site-packages/tenacity/__init__.py", line <n>, in __call__
result = fn(*args, **kwargs)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in _exec
assert self._condition(resp), "Failed to meet condition"
AssertionError: Failed to meet condition','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_loadbalancer_bgp.py", line 624, in test_loadbalancer_bgp_bfd_session
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 382, in __call__
    result = fn(*args, **kwargs)
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 150, in _exec
    assert self._condition(resp), "Failed to meet condition"
AssertionError: Failed to meet condition',139595647903,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('aa6626357ef2c8c7','File "<workspace>/tests/integration/tests/test_clustering.py", line <n>, in test_node_join_succeeds_when_original_control_plane_is_down
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_clustering.py", line 450, in test_node_join_succeeds_when_original_control_plane_is_down
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873379253,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('ad1ccc585ab91dc4','File "<workspace>/tests/integration/tests/test_loadbalancer_bgp.py", line <n>, in test_loadbalancer_bgp_frr_k8s_bfd_lifecycle
File "<workspace>/tests/integration/.tox/integration/lib/python3.<n>/site-packages/tenacity/__init__.py", line <n>, in __call__
result = fn(*args, **kwargs)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in _exec
raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''{\n "apiVersion": "v1",\n "items": [],\n "kind": "List",\n "metadata": {\n "resourceVersion": ""\n }\n}\n'' stderr=''''','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_loadbalancer_bgp.py", line 403, in test_loadbalancer_bgp_frr_k8s_bfd_lifecycle
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 553, in __call__
    result = fn(*args, **kwargs)
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 182, in _exec
    raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''{\n    "apiVersion": "v1",\n    "items": [],\n    "kind": "List",\n    "metadata": {\n        "resourceVersion": ""\n    }\n}\n'' stderr=''''',138478546004,3,3,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('b23345bfac804d7b','ModuleNotFoundError: No module named ''subunit''','ModuleNotFoundError: No module named ''subunit''',138881993795,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('b2fdc843a67d0cf8','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_upgrades
util.check_service_logs_for_panics(instance)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in check_service_logs_for_panics
assert False, "Panic/segfault traces found in service logs:\n" + "\n".join(
AssertionError: Panic/segfault traces found in service logs:','  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 138, in test_version_upgrades
    util.check_service_logs_for_panics(instance)
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 1509, in check_service_logs_for_panics
    assert False, "Panic/segfault traces found in service logs:\n" + "\n".join(
AssertionError: Panic/segfault traces found in service logs:',116172684836,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('b3bc028a2f006136','File "<workspace> line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.12/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''hostname'']'' returned non-zero exit status 255.','  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 88, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-3-6257a9'', ''--'', ''bash'', ''-c'', ''hostname'']'' returned non-zero exit status 255.',115063197866,1,1,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('b96bed0088c7dde6','File "<workspace> line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.12/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''multipass'', ''exec'', ''<instance>'', ''--'', ''sudo'', ''bash'', ''-c'', ''ETCDCTL_API=3 /tmp/test-etcd/etcdctl member add <instance> --peer-urls https://<ip>:2380 --cert /tmp/client-cert.pem --key /tmp/client-key.pem --cacert /tmp/ca-cert.pem --endpoints https://<ip>:2379,https://<ip>:2379 -w json'']'' returned non-zero exit status 127.','  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 87, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''multipass'', ''exec'', ''k8s-integration-2-a03f57'', ''--'', ''sudo'', ''bash'', ''-c'', ''ETCDCTL_API=3 /tmp/test-etcd/etcdctl member add k8s-integration-4-bb4e13 --peer-urls https://10.79.82.195:2380 --cert /tmp/client-cert.pem --key /tmp/client-key.pem --cacert /tmp/ca-cert.pem --endpoints https://10.79.82.3:2379,https://10.79.82.10:2379 -w json'']'' returned non-zero exit status 127.',116386089116,1,1,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('b9b71fcf791028da','File "<workspace>/tests/integration/tests/test_loadbalancer_bgp.py", line <n>, in test_loadbalancer_bgp_bfd_session
File "<workspace>/tests/integration/.tox/integration/lib/python3.<n>/site-packages/tenacity/__init__.py", line <n>, in __call__
result = fn(*args, **kwargs)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in _exec
raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''{\n "<ip>":{\n "neighborAddr":"<ip>",\n "remoteAs":65000,\n "localAs":65001,\n "localAsReplaceAsDualAs":false,\n "nbrExternalLink":true,\n "localRole":"undefined",\n "remoteRole":"undefined",\n "hostname":"<instance>",\n "bgpVersion":4,\n "remoteRouterId":"<ip>",\n "localRouterId":"<ip>",\n "bgpState":"Established",\n "bgpTimerUpMsec":56000,\n "bgpTimerUpString":"<ipv6>",\n "bgpTimerUpEstablishedEpoch":1795572221,\n "...[truncated 3746 chars]...al":"<ipv6>",\n "nexthopLocal":"<ipv6>",\n "bgpConnection":"sharedNetwork",\n "connectRetryTimer":30,\n "estimatedRttInMsecs":0,\n "bfdHoldTimerExpireInMsecs":9000,\n "bfdHoldTimerExpired":false,\n "readThread":"on",\n "writeThread":"on",\n "peerBfdInfo":{\n "type":"single hop",\n "detectMultiplier":3,\n "rxMinInterval":300,\n "txMinInterval":300,\n "status":"Down",\n "lastUpdate":"<ipv6>"\n }\n }\n}\n'' stderr=''''','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_loadbalancer_bgp.py", line 624, in test_loadbalancer_bgp_bfd_session
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 553, in __call__
    result = fn(*args, **kwargs)
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 182, in _exec
    raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''{\n  "10.57.33.225":{\n    "neighborAddr":"10.57.33.225",\n    "remoteAs":65000,\n    "localAs":65001,\n    "localAsReplaceAsDualAs":false,\n    "nbrExternalLink":true,\n    "localRole":"undefined",\n    "remoteRole":"undefined",\n    "hostname":"k8s-integration-2-65b7c3",\n    "bgpVersion":4,\n    "remoteRouterId":"10.57.33.225",\n    "localRouterId":"10.57.33.62",\n    "bgpState":"Established",\n    "bgpTimerUpMsec":56000,\n    "bgpTimerUpString":"00:00:56",\n    "bgpTimerUpEstablishedEpoch":1795572221,\n    "...[truncated 3746 chars]...al":"fd42:c2bf:854:13fb:216:3eff:fed5:6df3",\n    "nexthopLocal":"fe80::216:3eff:fed5:6df3",\n    "bgpConnection":"sharedNetwork",\n    "connectRetryTimer":30,\n    "estimatedRttInMsecs":0,\n    "bfdHoldTimerExpireInMsecs":9000,\n    "bfdHoldTimerExpired":false,\n    "readThread":"on",\n    "writeThread":"on",\n    "peerBfdInfo":{\n      "type":"single hop",\n      "detectMultiplier":3,\n      "rxMinInterval":300,\n      "txMinInterval":300,\n      "status":"Down",\n      "lastUpdate":"0:00:00:20"\n    }\n  }\n}\n'' stderr=''''',138873502355,3,3,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('baa0ed1c73cbdc79','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_downgrades_with_rollback
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel 1.34-classic/stable --classic'']'' returned non-zero exit status 1.
stderr: error: unable to contact snap store','File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 291, in test_version_downgrades_with_rollback
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 88, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-eb0b76'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel 1.34-classic/stable --classic'']'' returned non-zero exit status 1.
stderr: error: unable to contact snap store',116386405428,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('bacb2e3f1e53eb91','File "<workspace>/tests/integration/tests/test_annotations.py", line <n>, in test_disable_separate_feature_upgrades
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_annotations.py", line 136, in test_disable_separate_feature_upgrades
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873379130,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('bb40ddc3376ea7c1','File "<workspace>/tests/integration/tests/test_node_availability_zone.py", line <n>, in test_node_availability_zone
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_node_availability_zone.py", line 48, in test_node_availability_zone
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873388968,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('bd6eaa1c1177a033','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_upgrades
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''snap refresh --classic k8s --channel 1.35-classic/stable --amend'']'' returned non-zero exit status 1.','File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 135, in test_version_upgrades
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 88, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-5-215d64'', ''--'', ''bash'', ''-c'', ''snap refresh --classic k8s --channel 1.35-classic/stable --amend'']'' returned non-zero exit status 1.',118377349102,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('bd966e24408fb449','File "<workspace>/tests/integration/tests/test_kubectl.py", line <n>, in test_kubectl
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_kubectl.py", line 42, in test_kubectl
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873385815,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('bdbeeb32b7f81078','File "<workspace>/tests/integration/tests/test_clustering.py", line <n>, in test_etcd_learner_promotion
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_clustering.py", line 87, in test_etcd_learner_promotion
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873379113,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('c4dc8d585d42733f','File "<workspace>/tests/integration/tests/test_user_config.py", line <n>, in test_no_unnecessary_helm_revisions
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_user_config.py", line 85, in test_no_unnecessary_helm_revisions
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873390945,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('c6b1e9b8ae19cfed','File "<workspace> line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.12/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel 1.34-classic/stable --classic'']'' returned non-zero exit status 1.','  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 88, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-eb0b76'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel 1.34-classic/stable --classic'']'' returned non-zero exit status 1.',116386405428,1,1,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('c91aba6f97aa36b1','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_upgrades
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 132, in test_version_upgrades
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873480383,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('cbb87f101d781266','File "<workspace>/tests/integration/tests/test_clustering.py", line <n>, in test_join_with_custom_token_name
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_clustering.py", line 568, in test_join_with_custom_token_name
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 436, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',115063209899,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('ce41aa9f5a1fbfa9','File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''tar xzvf /tmp/registry_v2.8.3_linux_arm64.tar.gz -C /bin/ registry'']'' returned non-zero exit status 2.','  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 87, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-1-5e3f47-registry'', ''--'', ''bash'', ''-c'', ''tar xzvf /tmp/registry_v2.8.3_linux_arm64.tar.gz -C /bin/ registry'']'' returned non-zero exit status 2.',116172538016,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('cfdad54817091717','pip._vendor.urllib3.exceptions.ReadTimeoutError: HTTPSConnectionPool(host=''files.pythonhosted.org'', port=443): Read timed out.','pip._vendor.urllib3.exceptions.ReadTimeoutError: HTTPSConnectionPool(host=''files.pythonhosted.org'', port=443): Read timed out.',115606595549,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('d0f909e833a5044a','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_upgrades
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in check_snap_services_ready
raise last_error
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in check_snap_services_ready
service_status[service] == "active"
AssertionError: Service kubelet should be active, but it is inactive','File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 134, in test_version_upgrades
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 1854, in check_snap_services_ready
    raise last_error
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 1831, in check_snap_services_ready
    service_status[service] == "active"
AssertionError: Service kubelet should be active, but it is inactive',138873390887,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('d216e170608d6e51','File "<workspace>/tests/integration/tests/test_loadbalancer.py", line <n>, in test_loadbalancer_ipv6_only
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s x-wait-for network --timeout 20m'']'' returned non-zero exit status 1.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_loadbalancer.py", line 39, in test_loadbalancer_ipv6_only
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 92, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-6138df'', ''--'', ''bash'', ''-c'', ''k8s x-wait-for network --timeout 20m'']'' returned non-zero exit status 1.',138873386055,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('d48a71239753bf2b','File "<workspace>/tests/integration/tests/test_clustering.py", line <n>, in test_concurrent_cp_membership_operations
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_clustering.py", line 296, in test_concurrent_cp_membership_operations
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873379310,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('d49471bb9fa612d0','File "<workspace>/tests/integration/tests/test_clustering.py", line <n>, in test_control_plane_nodes
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_clustering.py", line 33, in test_control_plane_nodes
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873379162,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('d4bce8fad06b9fd4','File "<workspace>/tests/integration/tests/test_clustering.py", line <n>, in test_disa_stig_clustering
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_clustering.py", line 249, in test_disa_stig_clustering
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873379218,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('d5861ca66ee2d9b4','File "<workspace>/tests/integration/tests/test_airgapped.py", line <n>, in test_airgapped_with_image_mirror
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_airgapped.py", line 235, in test_airgapped_with_image_mirror
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873379092,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('d722795db15ed246','File "<workspace>/tests/integration/tests/test_gateway.py", line <n>, in test_gateway
assert gateway_ip, "No Gateway IP found."
AssertionError: No Gateway IP found.','  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_gateway.py", line 130, in test_gateway
    assert gateway_ip, "No Gateway IP found."
AssertionError: No Gateway IP found.',115606519544,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('d83171b8e7e554e5','File "<workspace>/tests/integration/tests/test_loadbalancer_bgp.py", line <n>, in test_loadbalancer_bgp_bfd_session
File "<workspace>/tests/integration/.tox/integration/lib/python3.<n>/site-packages/tenacity/__init__.py", line <n>, in __call__
result = fn(*args, **kwargs)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in _exec
raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''[\n {\n "multihop":false,\n "peer":"<ip>",\n "local":"<ip>",\n "vrf":"default",\n "interface":"eth0",\n "id":1578325777,\n "remote-id":0,\n "passive-mode":false,\n "log-session-changes":false,\n "status":"down",\n "downtime":301,\n "diagnostic":"ok",\n "remote-diagnostic":"ok",\n "type":"dynamic",\n "receive-interval":300,\n "transmit-interval":300,\n "echo-receive-interval":50,\n "echo-transmit-interval":0,\n "detect-multiplier":3,\n "remote-receive-interval":1000,\n "remote-transmit-interval":1000,\n "remote-echo-receive-interval":0,\n "remote-detect-multiplier":3,\n "rtt-min":0,\n "rtt-avg":0,\n "rtt-max":0\n }\n]\n'' stderr=''''','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_loadbalancer_bgp.py", line 567, in test_loadbalancer_bgp_bfd_session
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 553, in __call__
    result = fn(*args, **kwargs)
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 182, in _exec
    raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''[\n  {\n    "multihop":false,\n    "peer":"10.2.157.229",\n    "local":"10.2.157.209",\n    "vrf":"default",\n    "interface":"eth0",\n    "id":1578325777,\n    "remote-id":0,\n    "passive-mode":false,\n    "log-session-changes":false,\n    "status":"down",\n    "downtime":301,\n    "diagnostic":"ok",\n    "remote-diagnostic":"ok",\n    "type":"dynamic",\n    "receive-interval":300,\n    "transmit-interval":300,\n    "echo-receive-interval":50,\n    "echo-transmit-interval":0,\n    "detect-multiplier":3,\n    "remote-receive-interval":1000,\n    "remote-transmit-interval":1000,\n    "remote-echo-receive-interval":0,\n    "remote-detect-multiplier":3,\n    "rtt-min":0,\n    "rtt-avg":0,\n    "rtt-max":0\n  }\n]\n'' stderr=''''',138478546962,3,3,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('d87b7eabd6dd7094','E: Unable to locate package tox','E: Unable to locate package tox',116386376312,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('da6ba7b982998d76','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_feature_upgrades_inplace
File "<workspace>/tests/integration/.tox/integration/lib/python3.<n>/site-packages/tenacity/__init__.py", line <n>, in __call__
result = fn(*args, **kwargs)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in _exec
assert self._condition(resp), "Failed to meet condition"
AssertionError: Failed to meet condition','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 454, in test_feature_upgrades_inplace
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 382, in __call__
    result = fn(*args, **kwargs)
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 133, in _exec
    assert self._condition(resp), "Failed to meet condition"
AssertionError: Failed to meet condition',116386405521,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('de9d743139d8133c','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_upgrades
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''snap refresh --classic k8s --channel 1.33-classic/stable --amend'']'' returned non-zero exit status 1.','File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 103, in test_version_upgrades
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 51, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-8119ca'', ''--'', ''bash'', ''-c'', ''snap refresh --classic k8s --channel 1.33-classic/stable --amend'']'' returned non-zero exit status 1.',118376989223,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('dfeaf673308563b9','File "<workspace>/tests/integration/tests/test_smoke.py", line <n>, in test_smoke
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s status --wait-ready'']'' returned non-zero exit status 1.
stderr: Error: Failed to retrieve the cluster status.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_smoke.py", line 125, in test_smoke
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 92, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-29e0d7'', ''--'', ''bash'', ''-c'', ''k8s status --wait-ready'']'' returned non-zero exit status 1.
stderr: Error: Failed to retrieve the cluster status.',138873390401,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('e0ac6b603e274f49','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_downgrades_with_rollback
util.check_service_restarts(instance)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in check_service_restarts
not violations
AssertionError: Services have restarted more than 0 time(s): kubelet (<n> restarts)','  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 257, in test_version_downgrades_with_rollback
    util.check_service_restarts(instance)
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 1280, in check_service_restarts
    not violations
AssertionError: Services have restarted more than 0 time(s): kubelet (2 restarts)',116172512657,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('e32ac84cc9437b1f','File "<workspace> line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.12/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s kubectl apply -f -'']'' returned non-zero exit status 1.','  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 87, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-da028d'', ''--'', ''bash'', ''-c'', ''k8s kubectl apply -f -'']'' returned non-zero exit status 1.',116172550701,1,1,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('e444e8bbba287346','File "<workspace>/tests/integration/tests/test_clustering.py", line <n>, in test_concurrent_membership_restart_operations
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_clustering.py", line 420, in test_concurrent_membership_restart_operations
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 401, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',115606540841,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('e5c836d564d13b3e','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_downgrades_with_rollback
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel latest/edge/classic --classic'']'' returned non-zero exit status 1.','File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 251, in test_version_downgrades_with_rollback
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 88, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-f32637'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel latest/edge/classic --classic'']'' returned non-zero exit status 1.',115063241749,2,2,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('e6a0fc63534194b6','File "<workspace>/tests/integration/tests/test_cleanup.py", line <n>, in test_node_cleanup
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s x-wait-for dns --timeout 20m'']'' returned non-zero exit status 1.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_cleanup.py", line 41, in test_node_cleanup
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 92, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-3f1a9f'', ''--'', ''bash'', ''-c'', ''k8s x-wait-for dns --timeout 20m'']'' returned non-zero exit status 1.',138873379189,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('e6fbb54c7d6abe01','File "<workspace>/tests/integration/tests/test_dns.py", line <n>, in test_dns_ha_rebalancing
File "<workspace>/tests/integration/.tox/integration/lib/python3.<n>/site-packages/tenacity/__init__.py", line <n>, in __call__
result = fn(*args, **kwargs)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in _exec
raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout="''<instance> <instance>''" stderr=''''','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_dns.py", line 139, in test_dns_ha_rebalancing
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 382, in __call__
    result = fn(*args, **kwargs)
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 176, in _exec
    raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout="''k8s-integration-2-a93c35 k8s-integration-2-a93c35''" stderr=''''',137406524500,3,3,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('e73dde44dd15cd9e','File "<workspace>/tests/integration/tests/test_containerd.py", line <n>, in test_containerd
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_containerd.py", line 16, in test_containerd
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873381870,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('e76f676b00c7a5ca','File "<workspace>/tests/integration/tests/performance/test_perf_clustering.py", line <n>, in test_perf_clustering_bootstrap_cli
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''exec'', ''<instance>'', ''--'', ''bash'', ''-c'', ''snap remove k8s --purge'']'' returned non-zero exit status 10.
stderr: error: snap "k8s" has "service-control" change in progress','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/performance/test_perf_clustering.py", line 26, in test_perf_clustering_bootstrap_cli
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 100, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''exec'', ''k8s-integration-2-53fd28'', ''--'', ''bash'', ''-c'', ''snap remove k8s --purge'']'' returned non-zero exit status 10.
stderr: error: snap "k8s" has "service-control" change in progress',138478285470,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('eb8fa9ef8c5c6a46','File "<workspace>/tests/integration/tests/test_loadbalancer_bgp.py", line <n>, in test_loadbalancer_bgp_bfd_session
File "<workspace>/tests/integration/.tox/integration/lib/python3.<n>/site-packages/tenacity/__init__.py", line <n>, in __call__
result = fn(*args, **kwargs)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in _exec
raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=<output> stderr=<output>','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_loadbalancer_bgp.py", line 624, in test_loadbalancer_bgp_bfd_session
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 553, in __call__
    result = fn(*args, **kwargs)
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 182, in _exec
    raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''{\n  "10.185.226.128":{\n    "neighborAddr":"10.185.226.128",\n    "remoteAs":65000,\n    "localAs":65001,\n    "localAsReplaceAsDualAs":false,\n    "nbrExternalLink":true,\n    "localRole":"undefined",\n    "remoteRole":"undefined",\n    "hostname":"k8s-integration-2-011548",\n    "bgpVersion":4,\n    "remoteRouterId":"10.185.226.128",\n    "localRouterId":"10.185.226.95",\n    "bgpState":"Established",\n    "bgpTimerUpMsec":61000,\n    "bgpTimerUpString":"00:01:01",\n    "bgpTimerUpEstablishedEpoch":179566204...[truncated 3759 chars]...l":"fd42:1912:b27:f58d:216:3eff:fe05:e16d",\n    "nexthopLocal":"fe80::216:3eff:fe05:e16d",\n    "bgpConnection":"sharedNetwork",\n    "connectRetryTimer":30,\n    "estimatedRttInMsecs":3,\n    "bfdHoldTimerExpireInMsecs":10000,\n    "bfdHoldTimerExpired":false,\n    "readThread":"on",\n    "writeThread":"on",\n    "peerBfdInfo":{\n      "type":"single hop",\n      "detectMultiplier":3,\n      "rxMinInterval":300,\n      "txMinInterval":300,\n      "status":"Down",\n      "lastUpdate":"0:00:00:20"\n    }\n  }\n}\n'' stderr=''''',139595584529,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('edd44007115ea059','File "<workspace>/tests/integration/tests/test_cncf_conformance.py", line <n>, in test_cncf_conformance
assert failed_tests == 0, f"{failed_tests} tests failed"
AssertionError: 4 tests failed','  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_cncf_conformance.py", line 47, in test_cncf_conformance
    assert failed_tests == 0, f"{failed_tests} tests failed"
AssertionError: 4 tests failed',116386101876,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('f1ae9e093d594491','File "<workspace>/tests/integration/tests/test_external_etcd.py", line <n>, in test_external_etcd
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''multipass'', ''exec'', ''<instance>'', ''--'', ''sudo'', ''bash'', ''-c'', ''ETCDCTL_API=3 /tmp/test-etcd/etcdctl member add <instance> --peer-urls https://<ip>:2380 --cert /tmp/client-cert.pem --key /tmp/client-key.pem --cacert /tmp/ca-cert.pem --endpoints https://<ip>:2379,https://<ip>:2379 -w json'']'' returned non-zero exit status 127.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_external_etcd.py", line 49, in test_external_etcd
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 87, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''multipass'', ''exec'', ''k8s-integration-2-a03f57'', ''--'', ''sudo'', ''bash'', ''-c'', ''ETCDCTL_API=3 /tmp/test-etcd/etcdctl member add k8s-integration-4-bb4e13 --peer-urls https://10.79.82.195:2380 --cert /tmp/client-cert.pem --key /tmp/client-key.pem --cacert /tmp/ca-cert.pem --endpoints https://10.79.82.3:2379,https://10.79.82.10:2379 -w json'']'' returned non-zero exit status 127.',116386089116,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('f1f7aa514e976fc3','File "<workspace>/tests/integration/tests/test_airgapped.py", line <n>, in test_airgapped_with_proxy
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_airgapped.py", line 118, in test_airgapped_with_proxy
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873379109,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('f2730b03db60b443','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_downgrades_with_rollback
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel 1.32-classic/stable --classic'']'' returned non-zero exit status 1.','File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 248, in test_version_downgrades_with_rollback
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 87, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-799ea1'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel 1.32-classic/stable --classic'']'' returned non-zero exit status 1.',116386315726,2,2,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('f2771e93e9d86af2','File "<workspace>/tests/integration/tests/test_network.py", line <n>, in test_network
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_network.py", line 20, in test_network
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873387974,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('f286da8fcade174d','##[error]fatal: unable to access ''https://github.com/canonical/k8s-snap/'': gnutls_handshake() failed: The TLS connection was non-properly terminated.','##[error]fatal: unable to access ''https://github.com/canonical/k8s-snap/'': gnutls_handshake() failed: The TLS connection was non-properly terminated.',143890991904,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('f290de8f9597cab0','File "<workspace>/tests/integration/tests/test_annotations.py", line <n>, in test_no_remove
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s join-cluster <redacted>'']'' returned non-zero exit status 1.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_annotations.py", line 27, in test_no_remove
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 92, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-3-786b6f'', ''--'', ''bash'', ''-c'', ''k8s join-cluster <redacted>'']'' returned non-zero exit status 1.',138873379573,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('f3f4229ddd26290b','File "<workspace>/tests/integration/tests/test_loadbalancer.py", line <n>, in test_loadbalancer_bgp_annotation_peers_with_advertise_all_pools
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s x-wait-for network --timeout 20m'']'' returned non-zero exit status 1.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_loadbalancer.py", line 434, in test_loadbalancer_bgp_annotation_peers_with_advertise_all_pools
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 92, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-8933fd'', ''--'', ''bash'', ''-c'', ''k8s x-wait-for network --timeout 20m'']'' returned non-zero exit status 1.',138873387931,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('f600814ee15ec650','File "<workspace>/tests/integration/tests/test_clustering.py", line <n>, in test_worker_nodes
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in wait_until_k8s_ready
assert is_node_ready(control_node, node_name)
AssertionError','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_clustering.py", line 203, in test_worker_nodes
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 704, in wait_until_k8s_ready
    assert is_node_ready(control_node, node_name)
AssertionError',138873379472,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('f602fcf97c7a6eef','File "<workspace>/tests/integration/tests/test_loadbalancer_bgp.py", line <n>, in test_loadbalancer_bgp_bfd_session
File "<workspace>/tests/integration/.tox/integration/lib/python3.<n>/site-packages/tenacity/__init__.py", line <n>, in __call__
result = fn(*args, **kwargs)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in _exec
raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''[\n {\n "multihop":false,\n "peer":"<ip>",\n "local":"<ip>",\n "vrf":"default",\n "interface":"eth0",\n "id":2274058474,\n "remote-id":0,\n "passive-mode":false,\n "status":"down",\n "downtime":296,\n "diagnostic":"ok",\n "remote-diagnostic":"ok",\n "receive-interval":300,\n "transmit-interval":300,\n "echo-receive-interval":50,\n "echo-transmit-interval":0,\n "detect-multiplier":3,\n "remote-receive-interval":1000,\n "remote-transmit-interval":1000,\n "remote-echo-receive-interval":0,\n "remote-detect-multiplier":3,\n "rtt-min":0,\n "rtt-avg":0,\n "rtt-max":0\n }\n]\n'' stderr=''''','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_loadbalancer_bgp.py", line 567, in test_loadbalancer_bgp_bfd_session
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/.tox/integration/lib/python3.12/site-packages/tenacity/__init__.py", line 553, in __call__
    result = fn(*args, **kwargs)
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 182, in _exec
    raise _ConditionNotMetError(
test_util.util._ConditionNotMetError: Failed to meet condition: rc=0 stdout=''[\n  {\n    "multihop":false,\n    "peer":"10.229.86.2",\n    "local":"10.229.86.200",\n    "vrf":"default",\n    "interface":"eth0",\n    "id":2274058474,\n    "remote-id":0,\n    "passive-mode":false,\n    "status":"down",\n    "downtime":296,\n    "diagnostic":"ok",\n    "remote-diagnostic":"ok",\n    "receive-interval":300,\n    "transmit-interval":300,\n    "echo-receive-interval":50,\n    "echo-transmit-interval":0,\n    "detect-multiplier":3,\n    "remote-receive-interval":1000,\n    "remote-transmit-interval":1000,\n    "remote-echo-receive-interval":0,\n    "remote-detect-multiplier":3,\n    "rtt-min":0,\n    "rtt-avg":0,\n    "rtt-max":0\n  }\n]\n'' stderr=''''',138478656283,3,3,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('f73f0cc1acb27f79','File "<workspace>/tests/integration/tests/test_loadbalancer.py", line <n>, in test_loadbalancer_bgp_advertise_all_pools_annotation
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s x-wait-for network --timeout 20m'']'' returned non-zero exit status 1.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_loadbalancer.py", line 337, in test_loadbalancer_bgp_advertise_all_pools_annotation
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 92, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-d81a14'', ''--'', ''bash'', ''-c'', ''k8s x-wait-for network --timeout 20m'']'' returned non-zero exit status 1.',138873386361,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('f860f86f49a4fc22','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_downgrades_with_rollback
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel 1.33-classic/stable --classic'']'' returned non-zero exit status 1.','File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 291, in test_version_downgrades_with_rollback
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 88, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-4-bf60f3'', ''--'', ''bash'', ''-c'', ''snap refresh k8s --channel 1.33-classic/stable --classic'']'' returned non-zero exit status 1.',115063217543,2,2,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('fcc5baae93435446','File "<workspace>/tests/integration/tests/test_loadbalancer.py", line <n>, in test_loadbalancer_ipv6_dualstack
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s x-wait-for network --timeout 20m'']'' returned non-zero exit status 1.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_loadbalancer.py", line 51, in test_loadbalancer_ipv6_dualstack
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 92, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-2-8fedcb'', ''--'', ''bash'', ''-c'', ''k8s x-wait-for network --timeout 20m'']'' returned non-zero exit status 1.',138873386166,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('fdb5b251e1d6cbc4','File "<workspace>/tests/integration/tests/test_annotations.py", line <n>, in test_skip_services_stop_on_remove
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s join-cluster <redacted>'']'' returned non-zero exit status 1.','File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_annotations.py", line 68, in test_skip_services_stop_on_remove
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 92, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-3-a7f495'', ''--'', ''bash'', ''-c'', ''k8s join-cluster <redacted>'']'' returned non-zero exit status 1.',138873379169,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('fe86bfc3146f74a7','File "<workspace>/tests/integration/tests/test_version_upgrades.py", line <n>, in test_version_downgrades_with_rollback
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in run
return subprocess.run(command, **kwargs)
File "/usr/lib/python3.<n>/subprocess.py", line <n>, in run
raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''<instance>'', ''--'', ''bash'', ''-c'', ''k8s join-cluster <redacted>'']'' returned non-zero exit status 1.','File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_version_upgrades.py", line 225, in test_version_downgrades_with_rollback
  File "/home/ubuntu/actions-runner/_work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 92, in run
    return subprocess.run(command, **kwargs)
  File "/usr/lib/python3.12/subprocess.py", line 571, in run
    raise CalledProcessError(retcode, process.args,
subprocess.CalledProcessError: Command ''[''lxc'', ''shell'', ''k8s-integration-4-b5cef7'', ''--'', ''bash'', ''-c'', ''k8s join-cluster <redacted>'']'' returned non-zero exit status 1.',139595615828,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('b97c55de39ca00af','##[error]ERROR: Could not install packages due to an OSError: HTTPSConnectionPool(host=''files.pythonhosted.org'', port=443): Max retries exceeded with url: /packages/07/25/ee8c38ae72d66b844ce8eb9711ba905dba21ca1a8a0c960057c41cd23337/pip-26.3-py3-none-any.whl.metadata (Caused by SSLError(SSLEOFError(8, ''[SSL: UNEXPECTED_EOF_WHILE_READING] EOF occurred in violation of protocol (_ssl.c:1011)'')))','##[error]ERROR: Could not install packages due to an OSError: HTTPSConnectionPool(host=''files.pythonhosted.org'', port=443): Max retries exceeded with url: /packages/07/25/ee8c38ae72d66b844ce8eb9711ba905dba21ca1a8a0c960057c41cd23337/pip-26.3-py3-none-any.whl.metadata (Caused by SSLError(SSLEOFError(8, ''[SSL: UNEXPECTED_EOF_WHILE_READING] EOF occurred in violation of protocol (_ssl.c:1011)'')))',144704808907,5,4,'active',NULL,NULL);
INSERT INTO "signatures" VALUES('22b857ca5e65002d','File "<workspace>/tests/integration/tests/test_smoke.py", line <n>, in test_smoke
util.check_service_restarts(instance)
File "<workspace>/tests/integration/tests/test_util/util.py", line <n>, in check_service_restarts
not violations
AssertionError: Services have restarted more than 0 time(s): kube-controller-manager (<n> restarts), kube-scheduler (<n> restarts)','  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_smoke.py", line 129, in test_smoke
    util.check_service_restarts(instance)
  File "/home/runner/work/k8s-snap/k8s-snap/tests/integration/tests/test_util/util.py", line 1973, in check_service_restarts
    not violations
AssertionError: Services have restarted more than 0 time(s): kube-controller-manager (1 restarts), kube-scheduler (1 restarts)',144704829233,5,4,'active',NULL,NULL);
CREATE TABLE snap_provenance (
    channel  TEXT NOT NULL,
    arch     TEXT NOT NULL,
    revision INTEGER NOT NULL,
    built_sha TEXT NOT NULL,
    observed_at TEXT NOT NULL,
    PRIMARY KEY (channel, arch, revision)
);
CREATE TABLE tests (
    test_id INTEGER PRIMARY KEY,
    nodeid  TEXT NOT NULL UNIQUE,
    file    TEXT,
    owner   TEXT
);
INSERT INTO "tests" VALUES(0,'',NULL,NULL);
INSERT INTO "tests" VALUES(456567319283042404,'tests/test_node_taints.py::test_node_taints','tests/test_node_taints.py',NULL);
INSERT INTO "tests" VALUES(626283248852864754,'tests/test_snap_services.py::test_snap_services','tests/test_snap_services.py',NULL);
INSERT INTO "tests" VALUES(1221268159672579857,'tests/test_airgapped.py::test_airgapped_with_image_mirror','tests/test_airgapped.py',NULL);
INSERT INTO "tests" VALUES(1287304177846722168,'tests/test_annotations.py::test_skip_services_stop_on_remove','tests/test_annotations.py',NULL);
INSERT INTO "tests" VALUES(1412056433934365957,'tests/test_clustering.py::test_concurrent_worker_membership_operations','tests/test_clustering.py',NULL);
INSERT INTO "tests" VALUES(1502040164224341507,'tests/test_version_upgrades.py::test_version_upgrades','tests/test_version_upgrades.py',NULL);
INSERT INTO "tests" VALUES(1704408318753147925,'tests/test_loadbalancer.py::test_loadbalancer_bgp_single_peer','tests/test_loadbalancer.py',NULL);
INSERT INTO "tests" VALUES(1794786915324169134,'tests/test_gateway.py::test_gateway','tests/test_gateway.py',NULL);
INSERT INTO "tests" VALUES(2021453073612121776,'tests/test_config_propagation.py::test_config_propagation','tests/test_config_propagation.py',NULL);
INSERT INTO "tests" VALUES(2039451668356319422,'tests/test_metrics_server.py::test_metrics_server','tests/test_metrics_server.py',NULL);
INSERT INTO "tests" VALUES(2193181179406752005,'tests/test_cleanup.py::test_node_cleanup','tests/test_cleanup.py',NULL);
INSERT INTO "tests" VALUES(2202346266234481281,'tests/test_networking.py::test_ipv6_only_on_dualstack_infra','tests/test_networking.py',NULL);
INSERT INTO "tests" VALUES(2218571649646182836,'tests/test_bootstrap.py::test_microk8s_installed','tests/test_bootstrap.py',NULL);
INSERT INTO "tests" VALUES(2422760538260937780,'tests/test_node_availability_zone.py::test_node_availability_zone[etcd-True]','tests/test_node_availability_zone.py',NULL);
INSERT INTO "tests" VALUES(2490093336258191091,'tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_advertise_all_pools_annotation','tests/test_loadbalancer_bgp.py',NULL);
INSERT INTO "tests" VALUES(2511144541952828183,'tests/test_networking.py::test_with_fan_networking','tests/test_networking.py',NULL);
INSERT INTO "tests" VALUES(2710702283242608433,'tests/test_dns.py::test_dns_ha_rebalancing','tests/test_dns.py',NULL);
INSERT INTO "tests" VALUES(2763647047582861381,'tests/test_network.py::test_network','tests/test_network.py',NULL);
INSERT INTO "tests" VALUES(3005577891002492348,'tests/test_ingress.py::test_ingress','tests/test_ingress.py',NULL);
INSERT INTO "tests" VALUES(3143124657961596182,'tests/test_clustering.py::test_disa_stig_clustering','tests/test_clustering.py',NULL);
INSERT INTO "tests" VALUES(3336784062560493244,'tests/test_clustering.py::test_etcd_learner_promotion','tests/test_clustering.py',NULL);
INSERT INTO "tests" VALUES(3479370045047642975,'tests/test_loadbalancer.py::test_loadbalancer_ipv4','tests/test_loadbalancer.py',NULL);
INSERT INTO "tests" VALUES(3875043291561368943,'tests/test_storage.py::test_storage','tests/test_storage.py',NULL);
INSERT INTO "tests" VALUES(4248028288569174769,'tests/test_airgapped.py::test_airgapped_with_proxy','tests/test_airgapped.py',NULL);
INSERT INTO "tests" VALUES(4453464173578050782,'tests/test_annotations.py::test_no_remove','tests/test_annotations.py',NULL);
INSERT INTO "tests" VALUES(4509572574723864002,'tests/test_clustering.py::test_node_removal_during_concurrent_join','tests/test_clustering.py',NULL);
INSERT INTO "tests" VALUES(4517989819913392630,'tests/test_dns.py::test_dns_cluster_dns_propagates_to_late_joiners','tests/test_dns.py',NULL);
INSERT INTO "tests" VALUES(4528816879794418617,'tests/test_loadbalancer.py::test_loadbalancer_bgp_multi_peer_annotation','tests/test_loadbalancer.py',NULL);
INSERT INTO "tests" VALUES(4550280296834891443,'tests/test_clustering.py::test_control_plane_nodes','tests/test_clustering.py',NULL);
INSERT INTO "tests" VALUES(4558994298515762570,'tests/test_node_availability_zone.py::test_node_availability_zone[False]','tests/test_node_availability_zone.py',NULL);
INSERT INTO "tests" VALUES(4636070758974753331,'tests/test_clustering.py::test_mixed_concurrent_membership_operations','tests/test_clustering.py',NULL);
INSERT INTO "tests" VALUES(4826848027781065744,'tests/test_cleanup.py::test_node_cleanup_new_containerd_path','tests/test_cleanup.py',NULL);
INSERT INTO "tests" VALUES(4841900647150525261,'tests/test_loadbalancer.py::test_loadbalancer_ipv6_only','tests/test_loadbalancer.py',NULL);
INSERT INTO "tests" VALUES(5278883307534541841,'tests/test_version_upgrades.py::test_feature_upgrades_inplace','tests/test_version_upgrades.py',NULL);
INSERT INTO "tests" VALUES(5285235281532089170,'tests/test_node_availability_zone.py::test_node_availability_zone[True]','tests/test_node_availability_zone.py',NULL);
INSERT INTO "tests" VALUES(5491939323726093949,'tests/test_external_certificates.py::test_vault_intermediate_ca','tests/test_external_certificates.py',NULL);
INSERT INTO "tests" VALUES(5502629962786338651,'tests/test_user_config.py::test_user_config','tests/test_user_config.py',NULL);
INSERT INTO "tests" VALUES(5505640958385022528,'tests/test_clustering.py::test_join_with_custom_token_name','tests/test_clustering.py',NULL);
INSERT INTO "tests" VALUES(5521057603132540982,'tests/test_node_availability_zone.py::test_node_availability_zone[k8s-dqlite-True]','tests/test_node_availability_zone.py',NULL);
INSERT INTO "tests" VALUES(5527977302094999079,'tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_annotation_peers_with_advertise_all_pools','tests/test_loadbalancer_bgp.py',NULL);
INSERT INTO "tests" VALUES(5754509363163597688,'tests/test_kubectl.py::test_kubectl','tests/test_kubectl.py',NULL);
INSERT INTO "tests" VALUES(5946537373709334066,'tests/test_cleanup.py::test_containerd_base_dir_cli_flag','tests/test_cleanup.py',NULL);
INSERT INTO "tests" VALUES(5996455134349631606,'tests/test_external_certificates.py::test_vault_certificates','tests/test_external_certificates.py',NULL);
INSERT INTO "tests" VALUES(6241472316856987584,'tests/test_containerd.py::test_containerd','tests/test_containerd.py',NULL);
INSERT INTO "tests" VALUES(6614933435947409318,'tests/test_fips_images.py::test_fips_images','tests/test_fips_images.py',NULL);
INSERT INTO "tests" VALUES(6762723610637691384,'tests/test_loadbalancer.py::test_loadbalancer_bgp_annotation_peers_with_advertise_all_pools','tests/test_loadbalancer.py',NULL);
INSERT INTO "tests" VALUES(6826525042822379381,'tests/test_clustering.py::test_concurrent_membership_restart_operations','tests/test_clustering.py',NULL);
INSERT INTO "tests" VALUES(6842633019881208620,'tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_frr_k8s_bfd_lifecycle','tests/test_loadbalancer_bgp.py',NULL);
INSERT INTO "tests" VALUES(6964673204891189809,'tests/test_clustering.py::test_join_cp_with_duplicate_name_rejected','tests/test_clustering.py',NULL);
INSERT INTO "tests" VALUES(7068989555618619534,'tests/test_clustering.py::test_concurrent_cp_membership_operations','tests/test_clustering.py',NULL);
INSERT INTO "tests" VALUES(7077401888159820349,'tests/test_feature_controller.py::test_feature_controller','tests/test_feature_controller.py',NULL);
INSERT INTO "tests" VALUES(7079574325907854965,'tests/test_clustering_dqlite.py::test_control_plane_nodes_dqlite','tests/test_clustering_dqlite.py',NULL);
INSERT INTO "tests" VALUES(7155530846453764700,'tests/test_loadbalancer_bgp.py::test_loadbalancer_bgp_bfd_session','tests/test_loadbalancer_bgp.py',NULL);
INSERT INTO "tests" VALUES(7244552992735704255,'tests/test_loadbalancer.py::test_loadbalancer_bgp_advertise_all_pools_annotation','tests/test_loadbalancer.py',NULL);
INSERT INTO "tests" VALUES(7313142146399926102,'tests/test_version_upgrades.py::test_version_downgrades_with_rollback','tests/test_version_upgrades.py',NULL);
INSERT INTO "tests" VALUES(7326153894705912225,'tests/test_networking.py::test_dual_nic','tests/test_networking.py',NULL);
INSERT INTO "tests" VALUES(7375150042962644134,'tests/test_restart.py::test_restart','tests/test_restart.py',NULL);
INSERT INTO "tests" VALUES(7429979914946985454,'tests/test_networking.py::test_jumbo','tests/test_networking.py',NULL);
INSERT INTO "tests" VALUES(7503629074181835360,'tests/test_external_etcd.py::test_external_etcd','tests/test_external_etcd.py',NULL);
INSERT INTO "tests" VALUES(7660171653620483912,'tests/test_cncf_conformance.py::test_cncf_conformance','tests/test_cncf_conformance.py',NULL);
INSERT INTO "tests" VALUES(7756166567012155725,'tests/test_clustering.py::test_node_join_succeeds_when_original_control_plane_is_down','tests/test_clustering.py',NULL);
INSERT INTO "tests" VALUES(7783867012484795177,'tests/test_loadbalancer.py::test_loadbalancer_ipv6_dualstack','tests/test_loadbalancer.py',NULL);
INSERT INTO "tests" VALUES(7785840330297230171,'tests/test_control_plane_taints.py::test_control_plane_taints','tests/test_control_plane_taints.py',NULL);
INSERT INTO "tests" VALUES(7928141063688976800,'tests/test_smoke.py::test_smoke','tests/test_smoke.py',NULL);
INSERT INTO "tests" VALUES(8089224025658792372,'tests/test_annotations.py::test_disable_separate_feature_upgrades','tests/test_annotations.py',NULL);
INSERT INTO "tests" VALUES(8098600479927501842,'tests/test_dns.py::test_dns','tests/test_dns.py',NULL);
INSERT INTO "tests" VALUES(8208524497391909673,'tests/test_clustering.py::test_cert_refresh','tests/test_clustering.py',NULL);
INSERT INTO "tests" VALUES(8228492247415688296,'tests/test_external_certificates.py::test_partial_refresh','tests/test_external_certificates.py',NULL);
INSERT INTO "tests" VALUES(8236070923341823148,'tests/test_node_availability_zone.py::test_node_availability_zone[etcd-False]','tests/test_node_availability_zone.py',NULL);
INSERT INTO "tests" VALUES(8327346274532257147,'tests/test_clustering.py::test_worker_nodes','tests/test_clustering.py',NULL);
INSERT INTO "tests" VALUES(8531628513336458581,'tests/test_clustering.py::test_join_worker_with_duplicate_name_rejected','tests/test_clustering.py',NULL);
INSERT INTO "tests" VALUES(8814948320143085239,'tests/test_clustering_race.py::test_wrong_token_race','tests/test_clustering_race.py',NULL);
INSERT INTO "tests" VALUES(8818946055540338257,'tests/test_user_config.py::test_no_unnecessary_helm_revisions','tests/test_user_config.py',NULL);
CREATE TABLE workflows (
    workflow_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    file TEXT
);
INSERT INTO "workflows" VALUES(6837901422638880802,'Nightly','.github/workflows/nightly-test.yaml');
INSERT INTO "workflows" VALUES(7672858923462292708,'Weekly','.github/workflows/weekly-test.yaml');
CREATE INDEX jobs_by_signature ON jobs(signature_id);
CREATE INDEX jobs_by_run       ON jobs(run_id, attempt);
CREATE INDEX jobs_by_test      ON jobs(test_id);
CREATE UNIQUE INDEX one_live_issue_per_signature
    ON issues(signature_id, substrate)
    WHERE issue_state IN ('claiming','open');
CREATE UNIQUE INDEX one_issue_number
    ON issues(issue_number) WHERE issue_number IS NOT NULL;
CREATE VIEW v_signature_class AS
SELECT signature_id, substrate, failure_class, subclass, rule_id,
       confidence, classified_by
FROM (SELECT *, ROW_NUMBER() OVER (
          PARTITION BY signature_id, substrate
          ORDER BY (classified_by='human') DESC, ruleset_version DESC
      ) rn FROM signature_classifications
      WHERE classified_by <> 'rules'
         OR ruleset_version = COALESCE(
              (SELECT CAST(value AS INTEGER) FROM schema_meta
               WHERE key = 'ruleset_version'),
              (SELECT MAX(ruleset_version) FROM signature_classifications
               WHERE classified_by = 'rules')))
WHERE rn = 1;
CREATE VIEW v_job_class AS
SELECT job_id, run_id, attempt, config_id, test_id, signature_id,
       failure_class, subclass, classified_by
FROM (
  SELECT j.job_id, j.run_id, j.attempt, j.config_id, j.test_id, j.signature_id,
         COALESCE(sc.failure_class, rr.failure_class, 'unknown') AS failure_class,
         COALESCE(sc.subclass, rr.subclass)                      AS subclass,
         CASE WHEN sc.signature_id IS NOT NULL THEN sc.classified_by
              WHEN rr.router_rule_id IS NOT NULL THEN 'router'
              ELSE 'none' END                                    AS classified_by,
         ROW_NUMBER() OVER (PARTITION BY j.job_id
                            ORDER BY (sc.substrate <> '*') DESC) AS rn
  FROM jobs j
  JOIN configs cfg USING (config_id)
  LEFT JOIN router_rules rr USING (router_rule_id)
  LEFT JOIN v_signature_class sc
         ON sc.signature_id = j.signature_id
        AND sc.substrate IN ('*', cfg.substrate)
) WHERE rn = 1;
CREATE VIEW v_signature_stats AS
SELECT j.signature_id,
       COUNT(*)                    AS occurrences,
       COUNT(DISTINCT j.run_id)    AS runs_seen,
       COUNT(DISTINCT j.test_id)   AS tests_affected,
       COUNT(DISTINCT j.config_id) AS configs_affected,
       MIN(r.started_at) AS first_seen, MAX(r.started_at) AS last_seen
FROM jobs j JOIN runs r USING (run_id, attempt)
WHERE j.signature_id IS NOT NULL GROUP BY j.signature_id;
CREATE VIEW v_signature_context_stats AS
SELECT j.signature_id, cfg.substrate,
       COUNT(*) AS occurrences, COUNT(DISTINCT j.run_id) AS runs_seen,
       MIN(r.started_at) AS first_seen, MAX(r.started_at) AS last_seen
FROM jobs j JOIN runs r USING (run_id, attempt)
JOIN configs cfg USING (config_id)
WHERE j.signature_id IS NOT NULL GROUP BY j.signature_id, cfg.substrate;
CREATE VIEW v_flakes AS
SELECT j.signature_id, j.run_id, j.attempt, j.config_id, j.test_id
FROM jobs j
JOIN retry_outcomes ro
  ON ro.run_id = j.run_id AND ro.attempt = j.attempt + 1
 AND ro.config_id = j.config_id AND ro.test_id = j.test_id
WHERE ro.conclusion = 'success';
COMMIT;
