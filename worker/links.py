"""Which links we import, and finding the real post behind a short one."""

import re
from urllib.parse import urljoin, urlsplit

from curl_cffi import requests as browser

_HOSTS = {"instagram.com": "reel", "tiktok.com": "tiktok"}
_POST = re.compile(r"/(p|tv|reels?)/[\w-]+|/video/\d+|/photo/\d+")


def source_of(url: str) -> str | None:
    """'reel' or 'tiktok', or None for a link we don't import."""
    try:
        parts = urlsplit(url)
        host, port = (parts.hostname or "").lower(), parts.port
    except ValueError:
        return None
    if parts.scheme not in ("http", "https") or port not in (None, 80, 443) or parts.username:
        return None
    for domain, source in _HOSTS.items():
        if host == domain or host.endswith("." + domain):
            return source
    return None


def resolve(url: str) -> str:
    """Follows short share links (vm.tiktok.com/…, instagram.com/share/…) to
    the post, never leaving Instagram and TikTok. Returns the last link it got to."""
    for _ in range(5):
        path = urlsplit(url).path
        if _POST.search(path) and not path.startswith("/share/"):
            break
        try:
            response = browser.get(url, impersonate="chrome", allow_redirects=False, timeout=15)
        except browser.exceptions.RequestException:
            break
        target = urljoin(url, response.headers.get("location") or url)
        if target == url or source_of(target) is None or "/login" in target:
            break
        url = target
    return url
