import json
import subprocess

import pytest

import fetch
import links
import recipe
from fetch import Clip


def test_only_instagram_and_tiktok_links():
    assert links.source_of("https://www.instagram.com/reel/abc/?igsh=1") == "reel"
    assert links.source_of("https://vm.tiktok.com/xyz/") == "tiktok"
    for url in [
        "https://evilinstagram.com/reel/abc",
        "https://instagram.com.evil.com/reel/abc",
        "https://instagram.com@169.254.169.254/reel/abc",
        "https://instagram.com:8080/reel/abc",
        "http://169.254.169.254/computeMetadata/v1/",
        "file:///etc/passwd",
        "instagram.com/reel/abc",
        "https://[bad",
    ]:
        assert links.source_of(url) is None, url


def test_short_links_never_leave_the_two_sites(monkeypatch):
    hops = {
        "https://vm.tiktok.com/good/": "https://www.tiktok.com/@cook/video/123?x=1",
        "https://vm.tiktok.com/bad/": "http://169.254.169.254/",
        "https://www.instagram.com/share/reel/s1": "/reel/real1/",
        "https://www.instagram.com/share/reel/s2": "/accounts/login/?next=x",
    }
    seen = []

    class Response:
        def __init__(self, location):
            self.headers = {"location": location}

    def get(url, **_):
        seen.append(url)
        return Response(hops[url])

    monkeypatch.setattr(links.browser, "get", get)
    assert links.resolve("https://vm.tiktok.com/good/") == "https://www.tiktok.com/@cook/video/123?x=1"
    assert links.resolve("https://vm.tiktok.com/bad/") == "https://vm.tiktok.com/bad/"
    assert links.resolve("https://www.instagram.com/share/reel/s1") == "https://www.instagram.com/reel/real1/"
    assert links.resolve("https://www.instagram.com/share/reel/s2") == "https://www.instagram.com/share/reel/s2"
    assert all(links.source_of(url) for url in seen)


def test_caption_from_embed_page():
    page = (
        '<div class="Caption"><a class="CaptionUsername" href="x">cook</a><br />'
        "Lemon &amp; orzo<br/>400g orzo <a href='y'>#dinner</a>"
        '<div class="CaptionComments">View all</div></div>'
    )
    assert fetch.embed_caption(page) == "Lemon & orzo\n400g orzo #dinner"
    assert fetch.embed_caption("<html></html>") == ""


def test_shrink(tmp_path, monkeypatch):
    video = tmp_path / "upload.bin"
    make = ["ffmpeg", "-v", "error", "-f", "lavfi", "-i", "testsrc=s=720x1280:d=3", "-f", "lavfi", "-i", "sine=d=3"]
    subprocess.run([*make, "-f", "mov", str(video)], check=True)
    small = fetch.shrink(video)
    assert small.suffix == ".mp4" and small.stat().st_size > 0
    assert fetch._duration(small) == pytest.approx(3, abs=0.3)
    assert fetch.shrink(small) == small, "already fine"

    (tmp_path / "junk.bin").write_text("not a video")
    assert fetch.shrink(tmp_path / "junk.bin") is None


GOOD = {
    "is_recipe": True,
    "title": "  Lemon\norzo ",
    "minutes": 40,
    "portions": 6,
    "difficulty": "easy",
    "vegetarian": True,
    "freezes": False,
    "main_tag": "Pasta",
    "ingredients": [
        {"name": "Orzo", "quantity": 400, "unit": "g", "aisle": "pantry", "guessed": False},
        {"name": "Salt", "quantity": None, "unit": "", "aisle": "pantry", "guessed": False},
    ],
    "steps": ["Bake."],
}


def test_tidy_keeps_a_good_answer():
    out = recipe.tidy(GOOD)
    assert out == {k: v for k, v in GOOD.items() if k != "is_recipe"} | {"title": "Lemon orzo"}


def test_tidy_fits_odd_answers_to_the_table():
    out = recipe.tidy(
        GOOD
        | {
            "title": "x" * 500,
            "minutes": 0,
            "portions": 5000,
            "difficulty": "chef",
            "main_tag": "",
            "ingredients": [{"name": "Oil", "quantity": -1, "aisle": "spices"}, {"name": " "}, "junk"],
            "steps": ["", 3, "Stir."],
        }
    )
    assert len(out["title"]) == 120
    assert (out["minutes"], out["portions"], out["difficulty"], out["main_tag"]) == (30, 20, "easy", None)
    assert out["ingredients"] == [{"name": "Oil", "quantity": None, "unit": "", "aisle": "other", "guessed": False}]
    assert out["steps"] == ["Stir."]


@pytest.mark.parametrize("change", [{"is_recipe": False}, {"ingredients": []}, {"title": ""}])
def test_tidy_rejects_what_is_not_a_recipe(change):
    with pytest.raises(recipe.ImportProblem) as problem:
        recipe.tidy(GOOD | change)
    assert problem.value.code == "not_a_recipe"


class Reply:
    def __init__(self, status, body):
        self.status_code, self._body, self.text = status, body, json.dumps(body)

    def json(self):
        return self._body


def answer(content):
    return Reply(200, {"choices": [{"message": {"content": content}}]})


def ask(monkeypatch, tmp_path, *replies):
    sent, queue = [], list(replies)
    monkeypatch.setenv("OPENROUTER_API_KEY", "key")
    monkeypatch.setattr(recipe.time, "sleep", lambda _: None)
    monkeypatch.setattr(recipe.requests, "post", lambda url, **kw: (sent.append(kw), queue.pop(0))[1])
    video = tmp_path / "v.mp4"
    video.write_bytes(b"abc")
    return sent, lambda: recipe.write_recipe(Clip(video, "400g orzo"), "he")


def test_model_request_and_retry(monkeypatch, tmp_path):
    glitch = Reply(200, {"error": {"code": 503}})
    sent, write = ask(monkeypatch, tmp_path, glitch, answer("{cut off"), answer(json.dumps(GOOD)))
    assert write()["title"] == "Lemon orzo"
    assert len(sent) == 3
    system, user = sent[0]["json"]["messages"]
    assert "in Hebrew" in system["content"]
    assert user["content"][0]["text"].endswith("400g orzo")
    assert user["content"][1]["video_url"]["url"] == "data:video/mp4;base64,YWJj"


@pytest.mark.parametrize(("status", "code"), [(402, "no_credit"), (401, "failed")])
def test_model_refusals_are_not_retried(monkeypatch, tmp_path, status, code):
    sent, write = ask(monkeypatch, tmp_path, Reply(status, {}))
    with pytest.raises(recipe.ImportProblem) as problem:
        write()
    assert problem.value.code == code and len(sent) == 1
