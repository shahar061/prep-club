"""Gets a post's video and caption, or whatever part of it we can get."""

import html
import logging
import re
import subprocess
from dataclasses import dataclass
from pathlib import Path

import yt_dlp
from curl_cffi import requests as browser

from links import resolve, source_of

log = logging.getLogger(__name__)

# What we send to the model at most. Base64 adds a third on top.
MAX_VIDEO_BYTES = 12 * 1024 * 1024
MAX_SECONDS = 10 * 60


@dataclass
class Clip:
    video: Path | None
    caption: str


def fetch(url: str, folder: Path) -> Clip:
    """Downloads the video and caption. Instagram and TikTok refuse downloads
    now and then; many captions hold the whole recipe, so a caption alone is
    fine. Both empty means we got nothing."""
    url = resolve(url)
    video, caption = _download(url, folder)
    if video is None and not caption:
        caption = _public_caption(url)
    return Clip(video and shrink(video), caption)


def _download(url: str, folder: Path) -> tuple[Path | None, str]:
    options = {
        "allowed_extractors": [r"Instagram", r"TikTok"],
        "format": "b[height<=800][ext=mp4]/bv[height<=800][ext=mp4]+ba[ext=m4a]/b[ext=mp4]/bv+ba/b",
        "merge_output_format": "mp4",
        "outtmpl": str(folder / "video.%(ext)s"),
        "max_filesize": 100 * 1024 * 1024,
        # Photo posts have no video, but their caption still counts.
        "ignore_no_formats_error": True,
        "socket_timeout": 20,
        "retries": 2,
        "quiet": True,
        "noprogress": True,
        "logger": log,
    }
    caption = ""
    try:
        with yt_dlp.YoutubeDL(options) as ydl:
            info = ydl.extract_info(url, download=False)
            caption = _caption(info)
            entries = [e for e in info.get("entries") or [info] if e and e.get("formats")]
            if entries:
                ydl.process_ie_result(entries[0], download=True)
    except yt_dlp.utils.YoutubeDLError as error:
        log.warning("yt-dlp could not get %s: %s", url, error)
    videos = [p for p in folder.glob("video.*") if p.suffix != ".part" and p.stat().st_size > 0]
    return (videos[0] if videos else None), caption


def _caption(info: dict) -> str:
    for item in [info, *(info.get("entries") or [])]:
        if item and (item.get("description") or "").strip():
            return item["description"].strip()
    return ""


def _public_caption(url: str) -> str:
    """The caption from the pages both sites offer for embedding a post."""
    try:
        if source_of(url) == "tiktok":
            response = browser.get("https://www.tiktok.com/oembed", params={"url": url}, impersonate="chrome", timeout=15)
            return str(response.json().get("title") or "").strip() if response.ok else ""
        post = re.search(r"/(?:p|tv|reels?)/([\w-]+)", url)
        if not post:
            return ""
        response = browser.get(
            f"https://www.instagram.com/p/{post[1]}/embed/captioned/", impersonate="chrome", timeout=15
        )
        return embed_caption(response.text) if response.ok else ""
    except (browser.exceptions.RequestException, ValueError) as error:
        log.warning("no public caption for %s: %s", url, error)
        return ""


def embed_caption(page: str) -> str:
    """The caption out of Instagram's embed page."""
    block = re.search(r'<div class="Caption"[^>]*>(.*?)(?:<div class="CaptionComments"|</div>)', page, re.S)
    if not block:
        return ""
    text = re.sub(r'<a class="CaptionUsername".*?</a>', "", block[1], flags=re.S)
    text = re.sub(r"<br\s*/?>", "\n", text)
    return html.unescape(re.sub(r"<[^>]+>", "", text)).strip()


def shrink(video: Path) -> Path | None:
    """Re-encodes a video that is too big or not MP4. None if it isn't a video."""
    if video.suffix == ".mp4" and video.stat().st_size <= MAX_VIDEO_BYTES:
        return video
    small = video.with_name("small.mp4")
    # Bitrate that fits the limit, up to what looks fine at this size.
    seconds = min(_duration(video) or MAX_SECONDS, MAX_SECONDS)
    kbps = min(900, int(MAX_VIDEO_BYTES * 8 * 0.9 / seconds / 1000) - 64)
    command = [
        "ffmpeg", "-nostdin", "-v", "error", "-y", "-i", str(video), "-t", str(MAX_SECONDS),
        "-map", "0:v:0", "-map", "0:a:0?",
        "-vf", "scale=w='min(480,iw)':h=-2,fps=15", "-c:v", "libx264", "-preset", "veryfast", "-pix_fmt", "yuv420p",
        "-b:v", f"{kbps}k", "-maxrate", f"{kbps}k", "-bufsize", f"{kbps * 2}k",
        "-c:a", "aac", "-b:a", "64k", "-ac", "1", str(small),
    ]  # fmt: skip
    try:
        subprocess.run(command, check=True, timeout=240, capture_output=True)
    except (subprocess.CalledProcessError, subprocess.TimeoutExpired) as error:
        log.warning("ffmpeg failed: %s", getattr(error, "stderr", None) or error)
        return None
    return small


def _duration(video: Path) -> float | None:
    command = ["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(video)]
    try:
        return float(subprocess.run(command, check=True, timeout=30, capture_output=True, text=True).stdout)
    except (subprocess.SubprocessError, ValueError):
        return None
