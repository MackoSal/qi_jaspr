"""Fixtures for the end-to-end tests.

The tests run against the whole stack started by scripts/check_e2e.sh:
proxy + site + stub at E2E_BASE_URL (default http://localhost:8080).
Every test starts from the stub's seed data.
"""

from __future__ import annotations

import os
import urllib.request
from collections.abc import Iterator

import pytest
from playwright.sync_api import Browser, BrowserContext, ConsoleMessage, Page

BASE_URL = os.environ.get("E2E_BASE_URL", "http://localhost:8080")


@pytest.fixture(scope="session")
def base_url() -> str:
    return BASE_URL


@pytest.fixture(autouse=True)
def reset_stub() -> None:
    request = urllib.request.Request(f"{BASE_URL}/api/__test/reset", method="POST")
    with urllib.request.urlopen(request) as response:
        assert response.status == 204


@pytest.fixture
def browser_context_args(browser_context_args: dict) -> dict:
    return {**browser_context_args, "locale": "pl-PL"}


@pytest.fixture
def console_errors(page: Page) -> Iterator[list[str]]:
    """Collects console errors and uncaught exceptions of the page."""
    errors: list[str] = []

    def on_console(message: ConsoleMessage) -> None:
        if message.type == "error":
            errors.append(message.text)

    page.on("console", on_console)
    page.on("pageerror", lambda error: errors.append(str(error)))
    yield errors


@pytest.fixture
def no_js(browser: Browser, base_url: str) -> Iterator[BrowserContext]:
    """A browser context with JavaScript turned off."""
    context = browser.new_context(java_script_enabled=False, base_url=base_url, locale="pl-PL")
    yield context
    context.close()


def sign_in(page: Page, lang: str = "pl", email: str = "demo@example.com") -> None:
    page.goto(f"/{lang}/login")
    page.fill("#email", email)
    page.fill("#password", "demo1234")
    page.click("#login-submit")
