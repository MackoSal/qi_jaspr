"""The site in a real browser, through the proxy, against the stub."""

from __future__ import annotations

import re

from playwright.sync_api import BrowserContext, Page, expect

from tests.conftest import sign_in

PRODUCT_PL = "/pl/shop/herbata-zielona"


def test_root_redirects_by_language_and_switcher_changes_it(page: Page) -> None:
    page.goto("/")
    expect(page).to_have_url(re.compile(r"/pl$"))
    expect(page.locator("html")).to_have_attribute("lang", "pl")
    page.goto(PRODUCT_PL)
    page.click("#switch-language")
    expect(page).to_have_url(re.compile(r"/en/shop/green-tea$"))
    expect(page.locator("html")).to_have_attribute("lang", "en")
    expect(page.locator("#page-title")).to_have_text("Green tea 100 g")


def test_content_is_rendered_without_javascript(no_js: BrowserContext) -> None:
    page = no_js.new_page()
    page.goto(PRODUCT_PL)
    expect(page.locator("#page-title")).to_have_text("Herbata zielona 100 g")
    expect(page.locator("#price")).to_have_text("29,00\N{NO-BREAK SPACE}zł")
    page.goto("/en/blog/what-is-a-glaze")
    expect(page.locator("#page-title")).to_have_text("What is a glaze")
    expect(page.locator(".prose strong")).to_have_text("glassy coat")


def test_login_logout(page: Page) -> None:
    page.goto("/pl/login")
    page.fill("#email", "demo@example.com")
    page.fill("#password", "wrong")
    page.click("#login-submit")
    expect(page.locator("#login-error")).to_contain_text("Nieprawidłowy")
    sign_in(page)
    expect(page).to_have_url(re.compile(r"/pl/account$"))
    expect(page.locator("#greeting")).to_have_text("Witaj, Demo!")
    page.click("#logout")
    page.goto("/pl/account")
    expect(page).to_have_url(re.compile(r"/pl/login\?next="))


def test_unavailable_login_shows_a_friendly_message(page: Page) -> None:
    sign_in(page, email="down@example.com")
    expect(page.locator("#login-error")).to_contain_text("chwilowo niedostępne")


def test_add_to_cart_with_javascript_updates_the_badge(
    page: Page, console_errors: list[str]
) -> None:
    page.goto(PRODUCT_PL)
    expect(page.locator("#cart-count")).to_have_count(0)
    page.click("#add-to-cart")
    expect(page.locator("#added-to-cart")).to_be_visible()
    expect(page.locator("#cart-count")).to_have_text("1")
    expect(page).to_have_url(re.compile(PRODUCT_PL + "$"))  # stayed on the page
    page.goto("/pl")  # the badge loads the count on every page
    expect(page.locator("#cart-count")).to_have_text("1")
    assert console_errors == []


def test_add_to_cart_without_javascript_uses_the_form(no_js: BrowserContext) -> None:
    page = no_js.new_page()
    page.goto(PRODUCT_PL)
    page.click("#add-to-cart")
    expect(page).to_have_url(re.compile(r"/pl/cart$"))
    expect(page.locator("#cart-lines")).to_contain_text("Herbata zielona 100 g")


def _checkout(page: Page) -> None:
    sign_in(page, lang="en", email="demo@example.com")
    page.goto("/en/shop/photography-course")
    page.click("#add-to-cart")
    expect(page.locator("#cart-count")).to_have_text("1")
    page.goto("/en/cart")
    page.click("#checkout")
    expect(page.locator("#amount")).to_have_text("199.00 PLN")  # fake provider page


def test_checkout_and_payment(page: Page) -> None:
    _checkout(page)
    page.click("#pay")
    expect(page).to_have_url(re.compile(r"/en/checkout/return\?order=o-"))
    expect(page.locator("#order-status")).to_have_attribute("data-status", "paid")
    page.goto("/en/account")
    expect(page.locator("#course-access")).to_be_visible()
    expect(page.locator("#cart-count")).to_have_count(0)  # cart emptied by checkout


def test_cancelled_payment(page: Page) -> None:
    _checkout(page)
    page.click("#cancel")
    expect(page.locator("#order-status")).to_have_attribute("data-status", "cancelled")


def test_checkout_requires_sign_in(page: Page) -> None:
    page.goto(PRODUCT_PL)
    page.click("#add-to-cart")
    expect(page.locator("#cart-count")).to_have_text("1")
    page.goto("/pl/cart")
    page.click("#checkout")
    expect(page).to_have_url(re.compile(r"/pl/login\?next=%2Fpl%2Fcart"))
    page.fill("#email", "demo@example.com")
    page.fill("#password", "demo1234")
    page.click("#login-submit")
    expect(page).to_have_url(re.compile(r"/pl/cart$"))


def test_unknown_page_is_a_404(page: Page) -> None:
    response = page.goto("/pl/no-such-page")
    assert response is not None and response.status == 404
    expect(page.locator("#not-found")).to_be_visible()


def test_pages_have_no_console_errors(page: Page, console_errors: list[str]) -> None:
    for path in [
        "/pl",
        "/en/blog",
        "/pl/blog/czym-jest-glazura",
        "/en/shop",
        PRODUCT_PL,
        "/pl/login",
    ]:
        page.goto(path)
        page.wait_for_load_state("networkidle")
    assert console_errors == []
