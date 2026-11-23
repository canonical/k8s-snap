#
# Copyright 2026 Canonical, Ltd.
#
import base64
import hashlib
import io
import json
import sys
import unittest
import zipfile
from pathlib import Path
from unittest.mock import MagicMock, patch
from urllib.error import HTTPError

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from cmds import nightly  # noqa: E402

_UUID = "0123abcd-4567-89ab-cdef-0123456789ab"


def _zip(files: dict) -> bytes:
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, "w") as zf:
        for name, content in files.items():
            zf.writestr(name, content)
    return buf.getvalue()


def _json_response(payload: dict) -> MagicMock:
    resp = MagicMock()
    resp.__enter__.return_value = io.BytesIO(json.dumps(payload).encode("utf-8"))
    resp.__exit__.return_value = False
    return resp


def _record(test: str, attempt: str, **fields) -> dict:
    return {
        "os": "ubuntu:24.04",
        "arch": "amd64",
        "channel": "latest/edge",
        "artifact": "",
        "variant": "",
        "substrate": "lxd",
        "test": test,
        "attempt": attempt,
        **fields,
    }


class LatestResultArtifactsTests(unittest.TestCase):
    def test_keeps_newest_live_result_artifact_per_cell(self):
        artifacts = [
            {"id": 1, "name": f"result-a-{_UUID}", "expired": False},
            {"id": 3, "name": "result-a-ffffffff-ffff-ffff-ffff-ffffffffffff"},
            {"id": 2, "name": f"result-b-{_UUID}", "expired": False},
            {"id": 9, "name": f"result-b-{_UUID[::-1]}", "expired": True},
            {"id": 5, "name": "inspection-reports-a", "expired": False},
        ]

        ids = [a["id"] for a in nightly.latest_result_artifacts(artifacts)]

        self.assertEqual(ids, [3, 2])


class AggregateResultsTests(unittest.TestCase):
    def test_higher_attempt_wins_over_newer_artifact(self):
        first = _record("t", "2", status="failure")
        rerun = _record("t", "1", status="success")

        self.assertEqual(nightly.aggregate_results([(1, first), (2, rerun)]), [first])

    def test_newer_artifact_wins_on_same_attempt(self):
        old = _record("t", "1", status="failure")
        new = _record("t", "1", status="success")

        self.assertEqual(nightly.aggregate_results([(2, new), (1, old)]), [new])

    def test_unparsable_attempt_counts_as_zero(self):
        broken = _record("t", "n/a", status="failure")
        real = _record("t", "1", status="success")

        self.assertEqual(nightly.aggregate_results([(5, broken), (1, real)]), [real])

    def test_distinct_tests_are_kept(self):
        a, b = _record("a", "1"), _record("b", "1")

        self.assertEqual(nightly.aggregate_results([(1, a), (2, b)]), [a, b])


def _runtime_token(scp: str) -> str:
    claims = base64.urlsafe_b64encode(json.dumps({"scp": scp}).encode()).rstrip(b"=")
    return f"header.{claims.decode()}.sig"


class BackendIdsTests(unittest.TestCase):
    def test_reads_results_scope_from_token(self):
        token = _runtime_token("Actions.GenericRead:x Actions.Results:run-id:job-id")

        self.assertEqual(nightly.backend_ids(token), ("run-id", "job-id"))

    def test_rejects_token_without_results_scope(self):
        with self.assertRaises(ValueError):
            nightly.backend_ids(_runtime_token("Actions.GenericRead:x"))


class ResultsServiceClientTests(unittest.TestCase):
    def test_download_resolves_signed_url_from_camel_case_responses(self):
        listed = {
            "artifacts": [
                {
                    "workflowRunBackendId": "art-run",
                    "workflowJobRunBackendId": "art-job",
                    "databaseId": "42",
                    "name": "result-x",
                }
            ]
        }
        blob = MagicMock()
        blob.__enter__.return_value = io.BytesIO(b"zip-bytes")
        responses = [
            _json_response(listed),
            _json_response({"signedUrl": "https://blob/x?sig=s"}),
            blob,
        ]
        client = nightly.ResultsServiceClient(
            "https://results.example/path", _runtime_token("Actions.Results:run:job")
        )

        with patch.object(nightly, "urlopen", side_effect=responses) as m:
            data = client.download(42)

        self.assertEqual(data, b"zip-bytes")
        list_req, signed_req = m.call_args_list[0].args[0], m.call_args_list[1].args[0]
        self.assertEqual(
            list_req.full_url,
            "https://results.example/twirp/github.actions.results.api.v1."
            "ArtifactService/ListArtifacts",
        )
        self.assertEqual(
            json.loads(list_req.data),
            {
                "workflow_run_backend_id": "run",
                "workflow_job_run_backend_id": "job",
                "id_filter": "42",
            },
        )
        self.assertEqual(
            json.loads(signed_req.data),
            {
                "workflow_run_backend_id": "art-run",
                "workflow_job_run_backend_id": "art-job",
                "name": "result-x",
            },
        )
        self.assertEqual(m.call_args_list[2].args[0], "https://blob/x?sig=s")


class ListRunArtifactsTests(unittest.TestCase):
    def test_follows_pages_until_total_count(self):
        pages = [
            {"total_count": 3, "artifacts": [{"id": 1}, {"id": 2}]},
            {"total_count": 3, "artifacts": [{"id": 3}]},
        ]
        with patch.object(
            nightly, "urlopen", side_effect=[_json_response(p) for p in pages]
        ) as m:
            artifacts = nightly.list_run_artifacts("https://api", "o/r", "7", "tok")

        self.assertEqual([a["id"] for a in artifacts], [1, 2, 3])
        self.assertIn("page=2", m.call_args.args[0].full_url)


@patch.object(nightly.time, "sleep")
class FetchResultTests(unittest.TestCase):
    def _artifact(self, data: bytes) -> dict:
        digest = f"sha256:{hashlib.sha256(data).hexdigest()}"
        return {"id": 42, "name": "result-x", "digest": digest}

    def _fetch(self, client, artifact):
        return nightly._with_retries(
            "download artifact", nightly.fetch_result, client, artifact
        )

    def test_retries_connection_reset(self, _sleep):
        data = _zip({"result.json": '{"status": "success"}'})
        client = MagicMock()
        client.download.side_effect = [ConnectionResetError("reset"), data]

        self.assertEqual(
            self._fetch(client, self._artifact(data)), {"status": "success"}
        )
        self.assertEqual(client.download.call_count, 2)

    def test_gives_up_on_persistent_digest_mismatch(self, _sleep):
        data = _zip({"result.json": "{}"})
        client = MagicMock()
        client.download.return_value = _zip({"result.json": '{"other": 1}'})

        with self.assertRaisesRegex(RuntimeError, "digest validation failed"):
            self._fetch(client, self._artifact(data))
        self.assertEqual(client.download.call_count, nightly._ATTEMPTS)

    def test_reports_missing_result_json(self, _sleep):
        data = _zip({"other.txt": ""})
        client = MagicMock()
        client.download.return_value = data

        with self.assertRaisesRegex(RuntimeError, "missing result.json"):
            self._fetch(client, self._artifact(data))

    def test_does_not_retry_client_errors(self, _sleep):
        client = MagicMock()
        client.download.side_effect = HTTPError("url", 401, "Unauthorized", {}, None)

        with self.assertRaisesRegex(RuntimeError, "401"):
            self._fetch(client, self._artifact(b""))
        self.assertEqual(client.download.call_count, 1)


if __name__ == "__main__":
    unittest.main()
