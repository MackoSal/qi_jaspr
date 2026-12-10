"""Cookie policy, Origin check, safe redirects, and webhook signatures.

The stub implements these the way the real gateway should, so the site is
developed and tested against realistic behaviour.
"""

from __future__ import annotations

import hashlib
import hmac
from urllib.parse import urlsplit

from fastapi import Request, Response

from .settings import Settings


def set_cookie(response: Response, settings: Settings, name: str, value: str) -> None:
    response.set_cookie(
        name,
        value,
        httponly=True,
        samesite="lax",
        secure=settings.secure_cookies,
        path="/",
    )


def clear_cookie(response: Response, settings: Settings, name: str) -> None:
    response.delete_cookie(name, path="/", secure=settings.secure_cookies, samesite="lax")


def origin_allowed(request: Request, settings: Settings) -> bool:
    """A POST without an Origin header (curl, server-to-server) is allowed;
    one with an Origin header must name an allowed origin."""
    origin = request.headers.get("origin")
    return origin is None or origin in settings.allowed_origins


def safe_path(candidate: str | None, fallback: str) -> str:
    """Return `candidate` if it is a path on this site, else `fallback`.

    Prevents open redirects: `//evil.example`, `https://evil.example`, and
    backslash tricks are rejected.
    """
    if not candidate or not candidate.startswith("/") or candidate.startswith("//"):
        return fallback
    if "\\" in candidate or urlsplit(candidate).netloc:
        return fallback
    return candidate


def sign(body: bytes, secret: str) -> str:
    return hmac.new(secret.encode(), body, hashlib.sha256).hexdigest()


def signature_valid(body: bytes, signature: str | None, secret: str) -> bool:
    return signature is not None and hmac.compare_digest(sign(body, secret), signature)
