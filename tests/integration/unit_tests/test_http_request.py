#
# Copyright 2026 Canonical, Ltd.
#
import json
import shlex
import socketserver
import subprocess
import threading
from http.server import BaseHTTPRequestHandler, HTTPServer

import pytest
from test_util import (  # noqa: F401 (harness first avoids a circular import)
    harness,
    util,
)


class _EchoHandler(BaseHTTPRequestHandler):
    def _reply(self):
        length = int(self.headers.get("Content-Length") or 0)
        body = json.dumps(
            {
                "method": self.command,
                "path": self.path,
                "host": self.headers.get("Host"),
                "token": self.headers.get("capi-auth-token"),
                "data": self.rfile.read(length).decode(),
            }
        )
        self.send_response(200)
        self.end_headers()
        self.wfile.write(body.encode())

    do_GET = do_POST = _reply

    def log_message(self, *args):
        pass


class _UnixHTTPServer(socketserver.UnixStreamServer):
    def get_request(self):
        request, _ = super().get_request()
        return request, ("local", 0)


def _serve(server):
    threading.Thread(target=server.serve_forever, daemon=True).start()
    return server


@pytest.fixture
def tcp_server():
    server = _serve(HTTPServer(("127.0.0.1", 0), _EchoHandler))
    yield server
    server.shutdown()


@pytest.fixture
def unix_server(tmp_path):
    server = _serve(_UnixHTTPServer(str(tmp_path / "control.socket"), _EchoHandler))
    yield server
    server.shutdown()


def _run(cmd, check=True):
    # Harnesses run commands as `bash -c <shlex-joined command>`.
    return subprocess.run(
        ["bash", "-c", shlex.join(cmd)], check=check, capture_output=True
    )


def _json(cmd):
    return json.loads(_run(cmd).stdout)


def test_http_request_cmd_get_with_host_header(tcp_server):
    port = tcp_server.server_address[1]
    resp = _json(
        util.http_request_cmd(
            f"http://127.0.0.1:{port}/index?x=1", headers={"Host": "foo.bar.com"}
        )
    )
    assert resp["method"] == "GET"
    assert resp["path"] == "/index?x=1"
    assert resp["host"] == "foo.bar.com"


def test_http_request_cmd_post_over_unix_socket(unix_server):
    resp = _json(
        util.http_request_cmd(
            "http://localhost/1.0/x/capi/generate-join-token",
            method="POST",
            headers={"capi-auth-token": "secret"},
            data='{"name": "n"}',
            unix_socket=unix_server.server_address,
        )
    )
    assert resp == {
        "method": "POST",
        "path": "/1.0/x/capi/generate-join-token",
        "host": "localhost",
        "token": "secret",
        "data": '{"name": "n"}',
    }


def test_http_request_cmd_fails_when_unreachable(tmp_path):
    proc = _run(
        util.http_request_cmd(
            "http://localhost/", unix_socket=str(tmp_path / "missing.socket")
        ),
        check=False,
    )
    assert proc.returncode != 0
