"""Settings of the stub, read once from environment variables."""

from __future__ import annotations

import os
from dataclasses import dataclass


@dataclass(frozen=True)
class Settings:
    # Origins whose POST requests are accepted. A POST with any other Origin
    # header is refused with 403; a POST without one (curl, tests) is accepted.
    allowed_origins: frozenset[str]
    # True behind HTTPS: cookies get the __Host- prefix and the Secure flag.
    secure_cookies: bool
    # Shared secret of the payment webhook (HMAC-SHA256).
    webhook_secret: str
    # Seconds that a login of slow@example.com takes.
    slow_login_seconds: float
    # Enables POST /api/__test/reset, used by the end-to-end tests.
    test_endpoints: bool

    @property
    def session_cookie(self) -> str:
        return "__Host-session" if self.secure_cookies else "session"

    @property
    def cart_cookie(self) -> str:
        return "__Host-cart" if self.secure_cookies else "cart"

    @staticmethod
    def from_env() -> Settings:
        origins = os.environ.get("STUB_ALLOWED_ORIGINS", "http://localhost:8080")
        return Settings(
            allowed_origins=frozenset(o.strip() for o in origins.split(",") if o.strip()),
            secure_cookies=os.environ.get("STUB_SECURE_COOKIES", "0") == "1",
            webhook_secret=os.environ.get("STUB_WEBHOOK_SECRET", "dev-webhook-secret"),
            slow_login_seconds=float(os.environ.get("STUB_SLOW_LOGIN_SECONDS", "2")),
            test_endpoints=os.environ.get("STUB_TEST_ENDPOINTS", "1") == "1",
        )
