"""The import worker: a link or a video in, a draft recipe in Supabase out.

POST /imports, with the user's Supabase access token as the bearer token:
  application/json  {"url": "https://www.instagram.com/reel/…", "language": "en"}
  video/*           the file itself, with ?language=en
Answers 202 {"id": …} at once. The work goes on in the background, and the app
follows the row in recipe_imports.

The worker has no Supabase key of its own. Everything it reads or writes there
goes through the user's token, so row-level security and the daily limit in
start_import apply to it as well.
"""

import logging
import os
import shutil
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import requests
from flask import Flask, jsonify, request

from fetch import Clip, fetch, shrink
from links import source_of
from recipe import LANGUAGES, ImportProblem, write_recipe

logging.basicConfig(level=logging.INFO, format="%(levelname)s %(name)s: %(message)s")
log = logging.getLogger("worker")

# Cloud Run refuses requests over 32 MiB; the app checks for 30 MB first.
MAX_UPLOAD_BYTES = 31 * 1024 * 1024

app = Flask(__name__)
app.config["MAX_CONTENT_LENGTH"] = MAX_UPLOAD_BYTES
# Two at a time keeps memory in check; more wait their turn.
jobs = ThreadPoolExecutor(max_workers=2)


class Supabase:
    """The few calls we make, as the signed-in user."""

    def __init__(self, token: str):
        self._url = os.environ["SUPABASE_URL"].rstrip("/") + "/rest/v1"
        self._headers = {"apikey": os.environ["SUPABASE_PUBLISHABLE_KEY"], "Authorization": f"Bearer {token}"}

    def start_import(self, link: str | None, source: str, language: str) -> requests.Response:
        body = {"link": link, "link_source": source, "recipe_language": language}
        return requests.post(f"{self._url}/rpc/start_import", json=body, headers=self._headers, timeout=20)

    def update(self, import_id: str, **values) -> None:
        response = requests.patch(
            f"{self._url}/recipe_imports", params={"id": f"eq.{import_id}"}, json=values, headers=self._headers, timeout=20
        )
        response.raise_for_status()


@app.get("/")
def health():
    return jsonify(ok=True)


@app.post("/imports")
def start():
    scheme, _, token = request.headers.get("Authorization", "").partition(" ")
    if scheme.lower() != "bearer" or not token:
        return jsonify(error="not_signed_in"), 401

    is_video = request.mimetype.startswith("video/")
    if is_video:
        url, source, language = None, "manual", request.args.get("language")
    else:
        body = request.get_json(silent=True)
        body = body if isinstance(body, dict) else {}
        url, language = body.get("url"), body.get("language")
        source = source_of(url) if isinstance(url, str) and len(url) <= 2000 else None
        if source is None:
            return jsonify(error="not_supported"), 400
    if language not in LANGUAGES:
        language = "en"

    # Supabase checks the token and the daily limit here, before any real work.
    supabase = Supabase(token)
    try:
        started = supabase.start_import(url, source, language)
    except requests.RequestException:
        log.exception("Supabase is unreachable")
        return jsonify(error="failed"), 502
    if started.status_code in (401, 403):
        return jsonify(error="not_signed_in"), 401
    if not started.ok:
        if "too_many_imports" in started.text:
            return jsonify(error="too_many_imports"), 429
        log.error("start_import: %s %s", started.status_code, started.text[:300])
        return jsonify(error="failed"), 502
    import_id = started.json()

    folder = Path(tempfile.mkdtemp(prefix="import-"))
    try:
        if is_video:
            with open(folder / "upload.bin", "wb") as file:
                shutil.copyfileobj(request.stream, file)
        jobs.submit(run, supabase, import_id, url, language, folder)
    except Exception:
        shutil.rmtree(folder, ignore_errors=True)
        supabase.update(import_id, status="failed", error="failed")
        raise
    return jsonify(id=import_id), 202


def run(supabase: Supabase, import_id: str, url: str | None, language: str, folder: Path) -> None:
    try:
        try:
            supabase.update(import_id, status="fetching")
            clip = fetch(url, folder) if url else Clip(shrink(folder / "upload.bin"), "")
            if clip.video is None and not clip.caption:
                raise ImportProblem("unavailable")
            log.info("import %s: video=%s, caption=%d characters", import_id, clip.video is not None, len(clip.caption))
            supabase.update(import_id, status="watching")
            supabase.update(import_id, status="ready", draft=write_recipe(clip, language))
        except ImportProblem as problem:
            log.warning("import %s: %s", import_id, problem)
            supabase.update(import_id, status="failed", error=problem.code)
        except Exception:
            log.exception("import %s", import_id)
            supabase.update(import_id, status="failed", error="failed")
    except requests.RequestException:
        # The app gives up on an import that stops moving, so nothing hangs.
        log.exception("import %s: could not save the outcome", import_id)
    finally:
        shutil.rmtree(folder, ignore_errors=True)
