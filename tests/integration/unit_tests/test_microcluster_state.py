#
# Copyright 2026 Canonical, Ltd.
#
from test_util import harness  # noqa: F401
from test_util import util


def test_parse_member_addresses_from_cluster_file():
    content = (
        "- ID: 3297041220608546238\n"
        "  Address: 10.72.106.189:6400\n"
        "  Role: 0\n"
        "- ID: 14127692899096833850\n"
        "  Address: 10.72.106.148:6400\n"
        "  Role: 2\n"
    )
    assert util.parse_member_addresses(content) == [
        "10.72.106.189:6400",
        "10.72.106.148:6400",
    ]


def test_parse_member_addresses_from_info_file():
    content = "ID: 3297041220608546238\n" "Address: 10.72.106.189:6400\n" "Role: 0\n"
    assert util.parse_member_addresses(content) == ["10.72.106.189:6400"]


def test_parse_member_addresses_ignores_non_member_lines():
    content = (
        "schema: 1\n"
        "  something Address: shaped line\n"
        "Address: 10.0.0.1:6400 \n"
        "Address:\n"
    )
    assert util.parse_member_addresses(content) == ["10.0.0.1:6400"]


def test_parse_member_addresses_empty_content():
    assert util.parse_member_addresses("") == []
