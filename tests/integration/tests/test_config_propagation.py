#
# Copyright 2026 Canonical, Ltd.
#
import logging
from typing import List

import pytest
import yaml
from test_util import config, harness, tags, util

LOG = logging.getLogger(__name__)


@pytest.mark.node_count(3)
@pytest.mark.tags(tags.NIGHTLY, tags.PROMOTE_CANDIDATE)
def test_config_propagation(instances: List[harness.Instance]):
    initial_node = instances[0]
    joining_cplane_node = instances[1]
    joining_worker_node = instances[2]

    join_token = util.get_join_token(initial_node, joining_cplane_node)
    join_token_2 = util.get_join_token(initial_node, joining_worker_node, "--worker")

    assert join_token != join_token_2

    util.join_cluster(joining_cplane_node, join_token)
    util.join_cluster(joining_worker_node, join_token_2)

    util.wait_until_k8s_ready(initial_node, instances)

    initial_node.exec(["k8s", "set", "dns.cluster-domain=integration.local"])

    for instance in (joining_cplane_node, joining_worker_node):
        util.stubbornly(retries=5, delay_s=10).on(instance).until(
            lambda p: yaml.safe_load(p.stdout).get("clusterDomain")
            == "integration.local"
        ).exec(["cat", config.KUBELET_DYNAMIC_CONFIG_FILE])
