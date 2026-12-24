import json
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

import pytest

import app as worker
from fetch import Clip
from recipe import ImportProblem


@pytest.fixture
def supabase(monkeypatch):
    """A stand-in for Supabase's REST API that remembers what it was sent."""
    state = {"calls": [], "start": (200, "import-1")}

    class Handler(BaseHTTPRequestHandler):
        def _answer(self):
            body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
            state["calls"].append((self.command, self.path, self.headers["Authorization"], body))
            status, reply = state["start"] if "start_import" in self.path else (204, None)
            self.send_response(status)
            data = b"" if reply is None else json.dumps(reply).encode()
            self.send_header("Content-Length", str(len(data)))
            self.end_headers()
            self.wfile.write(data)

        do_POST = do_PATCH = _answer

        def log_message(self, *_):
            pass

    server = ThreadingHTTPServer(("127.0.0.1", 0), Handler)
    threading.Thread(target=server.serve_forever, daemon=True).start()
    monkeypatch.setenv("SUPABASE_URL", f"http://127.0.0.1:{server.server_port}")
    monkeypatch.setenv("SUPABASE_PUBLISHABLE_KEY", "public")

    class Now:
        def submit(self, job, *args):
            job(*args)

    monkeypatch.setattr(worker, "jobs", Now())
    yield state
    server.shutdown()


def post(**kwargs):
    headers = {"Authorization": "Bearer user-token"}
    return worker.app.test_client().post("/imports", headers=headers, **kwargs)


LINK = {"url": "https://www.instagram.com/reel/abc/", "language": "he"}


def updates(supabase):
    return [body for method, _, _, body in supabase["calls"] if method == "PATCH"]


def test_a_link_becomes_a_draft(supabase, monkeypatch):
    seen = {}

    def write(clip, language):
        seen.update(clip=clip, language=language)
        return {"title": "Orzo"}

    monkeypatch.setattr(worker, "fetch", lambda url, folder: Clip(None, f"caption of {url}"))
    monkeypatch.setattr(worker, "write_recipe", write)
    response = post(json=LINK)
    assert (response.status_code, response.json) == (202, {"id": "import-1"})
    method, path, auth, body = supabase["calls"][0]
    assert path == "/rest/v1/rpc/start_import" and auth == "Bearer user-token"
    assert body == {"link": LINK["url"], "link_source": "reel", "recipe_language": "he"}
    assert supabase["calls"][-1][1] == "/rest/v1/recipe_imports?id=eq.import-1"
    assert updates(supabase) == [
        {"status": "fetching"},
        {"status": "watching"},
        {"status": "ready", "draft": {"title": "Orzo"}},
    ]
    assert seen == {"clip": Clip(None, f"caption of {LINK['url']}"), "language": "he"}


def test_a_video_file_is_used_and_cleaned_up(supabase, monkeypatch):
    seen = {}

    def shrink(path):
        seen.update(path=path, bytes=path.read_bytes())
        return path

    monkeypatch.setattr(worker, "shrink", shrink)
    monkeypatch.setattr(worker, "write_recipe", lambda clip, language: {"title": language})
    response = post(data=b"video bytes", content_type="video/mp4", query_string={"language": "he"})
    assert response.status_code == 202
    assert supabase["calls"][0][3] == {"link": None, "link_source": "manual", "recipe_language": "he"}
    assert seen["bytes"] == b"video bytes" and not seen["path"].parent.exists()
    assert updates(supabase)[-1] == {"status": "ready", "draft": {"title": "he"}}


def raises(error):
    def fail(*_):
        raise error

    return fail


@pytest.mark.parametrize(
    ("clip", "write", "code"),
    [
        (Clip(None, ""), None, "unavailable"),
        (Clip(None, "x"), raises(ImportProblem("not_a_recipe")), "not_a_recipe"),
        (Clip(None, "x"), raises(RuntimeError("bug")), "failed"),
    ],
)
def test_failures_reach_the_app(supabase, monkeypatch, clip, write, code):
    monkeypatch.setattr(worker, "fetch", lambda *_: clip)
    monkeypatch.setattr(worker, "write_recipe", write)
    assert post(json=LINK).status_code == 202
    assert updates(supabase)[-1] == {"status": "failed", "error": code}


def test_refusals(supabase):
    assert worker.app.test_client().post("/imports", json=LINK).status_code == 401
    assert supabase["calls"] == []
    assert post(json={"url": "http://169.254.169.254/"}).status_code == 400
    assert post(json=["x"]).status_code == 400
    assert post(data=b"x" * (worker.MAX_UPLOAD_BYTES + 1), content_type="video/mp4").status_code == 413
    supabase["calls"].clear()
    for start, status in [
        ((401, {"message": "JWT expired"}), 401),
        ((400, {"message": "too_many_imports"}), 429),
        ((500, {"message": "?"}), 502),
    ]:
        supabase["start"] = start
        assert post(json=LINK).status_code == status
    assert updates(supabase) == []
