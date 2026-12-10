"""The stub gateway: every endpoint of contract/openapi.yaml, backed by memory.

Run it with `uv run uvicorn gateway_stub.app:app --port 8000`.
"""

from __future__ import annotations

import asyncio
import html
import json
from typing import Annotated, Any, Literal
from urllib.parse import quote

from fastapi import FastAPI, HTTPException, Query, Request, Response
from fastapi.exceptions import RequestValidationError
from fastapi.responses import HTMLResponse, JSONResponse, RedirectResponse
from starlette.exceptions import HTTPException as StarletteHTTPException

from . import security
from .settings import Settings
from .state import Store, order_json

Lang = Literal["pl", "en"]
LangQuery = Annotated[Lang, Query()]
FORM_TYPE = "application/x-www-form-urlencoded"


def create_app(settings: Settings | None = None) -> FastAPI:
    settings = settings or Settings.from_env()
    app = FastAPI(title="qi_jaspr gateway stub", docs_url=None, redoc_url=None, openapi_url=None)
    app.state.settings = settings
    app.state.store = Store.load()

    def store() -> Store:
        return app.state.store

    # ── errors: always {"error": "..."} as the contract says ───────────────
    @app.exception_handler(StarletteHTTPException)
    async def http_error(_: Request, exc: StarletteHTTPException) -> JSONResponse:
        # Keep the exception's headers, e.g. `Allow` on 405 (RFC 9110).
        return JSONResponse(
            {"error": str(exc.detail)}, status_code=exc.status_code, headers=exc.headers
        )

    @app.exception_handler(RequestValidationError)
    async def validation_error(_: Request, exc: RequestValidationError) -> JSONResponse:
        first = exc.errors()[0] if exc.errors() else {}
        where = ".".join(str(p) for p in first.get("loc", ()))
        return JSONResponse({"error": f"invalid {where}: {first.get('msg', '')}"}, status_code=400)

    @app.middleware("http")
    async def origin_check(request: Request, call_next: Any) -> Response:
        is_webhook = request.url.path == "/api/webhooks/payments"
        if (
            request.method == "POST"
            and not is_webhook
            and not security.origin_allowed(request, settings)
        ):
            return JSONResponse({"error": "cross-site request refused"}, status_code=403)
        return await call_next(request)

    def see_other(location: str) -> RedirectResponse:
        return RedirectResponse(location, status_code=303)

    def current_user(request: Request) -> dict[str, Any] | None:
        return store().user_for_session(request.cookies.get(settings.session_cookie))

    async def form_data(request: Request) -> dict[str, str]:
        if request.headers.get("content-type", "").split(";")[0].strip() != FORM_TYPE:
            raise HTTPException(400, "expected an HTML form")
        form = await request.form()
        return {k: v for k, v in form.items() if isinstance(v, str)}

    def form_lang(form: dict[str, str]) -> str:
        lang = form.get("lang", "")
        if lang not in ("pl", "en"):
            raise HTTPException(400, "invalid lang")
        return lang

    # ── content ──────────────────────────────────────────────────────────
    @app.get("/api/pages/home")
    def home_page(lang: LangQuery) -> dict[str, Any]:
        return store().catalog["home"][lang]

    def product_summary(p: dict[str, Any], lang: str) -> dict[str, Any]:
        return {
            "id": p["id"],
            "slug": p["slug"][lang],
            "kind": p["kind"],
            "name": p["name"][lang],
            "summary": p["summary"][lang],
            "price": {"amount_minor": p["price_minor"], "currency": "PLN"},
            "image_url": p["image_url"],
        }

    @app.get("/api/products")
    def list_products(lang: LangQuery) -> dict[str, Any]:
        return {"items": [product_summary(p, lang) for p in store().products]}

    @app.get("/api/products/{slug}")
    def get_product(slug: str, lang: LangQuery) -> dict[str, Any]:
        p = store().product_by_slug(slug, lang)
        if p is None:
            raise HTTPException(404, "no such product")
        return {
            **product_summary(p, lang),
            "description_md": p["description_md"][lang],
            "lead_time_days": p["lead_time_days"],
            "alternates": p["slug"],
        }

    def post_summary(p: dict[str, Any], lang: str) -> dict[str, Any]:
        return {
            "slug": p["slug"][lang],
            "title": p["title"][lang],
            "excerpt": p["excerpt"][lang],
            "published_at": p["published_at"],
            "author": p["author"],
        }

    @app.get("/api/posts")
    def list_posts(lang: LangQuery) -> dict[str, Any]:
        return {"items": [post_summary(p, lang) for p in store().posts_sorted()]}

    @app.get("/api/posts/{slug}")
    def get_post(slug: str, lang: LangQuery) -> dict[str, Any]:
        p = store().post_by_slug(slug, lang)
        if p is None:
            raise HTTPException(404, "no such post")
        return {**post_summary(p, lang), "body_md": p["body_md"][lang], "alternates": p["slug"]}

    # ── auth ─────────────────────────────────────────────────────────────
    @app.post("/api/auth/login")
    async def login(request: Request) -> Response:
        form = await form_data(request)
        lang = form_lang(form)
        next_path = security.safe_path(form.get("next"), f"/{lang}/account")
        back = f"/{lang}/login?next={quote(next_path, safe='')}&error="
        user = store().user_by_email(form.get("email", ""))
        if user is not None and user["scenario"] == "down":
            return see_other(back + "unavailable")
        if user is None or user["password"] != form.get("password", ""):
            return see_other(back + "invalid")
        if user["scenario"] == "slow":
            await asyncio.sleep(settings.slow_login_seconds)
        response = see_other(next_path)
        token = store().create_session(user["id"])
        security.set_cookie(response, settings, settings.session_cookie, token)
        return response

    @app.post("/api/auth/logout")
    async def logout(request: Request) -> Response:
        lang = form_lang(await form_data(request))
        store().sessions.pop(request.cookies.get(settings.session_cookie, ""), None)
        response = see_other(f"/{lang}")
        security.clear_cookie(response, settings, settings.session_cookie)
        return response

    @app.get("/api/me")
    def me(request: Request) -> dict[str, Any]:
        user = current_user(request)
        if user is None:
            raise HTTPException(401, "not signed in")
        return {"id": user["id"], "email": user["email"], "name": user["name"]}

    # ── cart ─────────────────────────────────────────────────────────────
    @app.get("/api/cart")
    def get_cart(request: Request, lang: LangQuery = "pl") -> dict[str, Any]:
        return store().cart_json(request.cookies.get(settings.cart_cookie), lang)

    def parse_quantity(raw: object) -> int:
        try:
            qty = int(str(raw))
        except ValueError:
            raise HTTPException(400, "invalid quantity") from None
        if not 1 <= qty <= 99:
            raise HTTPException(400, "invalid quantity")
        return qty

    @app.post("/api/cart/items")
    async def add_to_cart(request: Request, lang: LangQuery = "pl") -> Response:
        content_type = request.headers.get("content-type", "").split(";")[0].strip()
        if content_type == "application/json":
            try:
                body = json.loads(await request.body())
            except ValueError:
                raise HTTPException(400, "invalid JSON") from None
            if not isinstance(body, dict) or not isinstance(body.get("product_id"), str):
                raise HTTPException(400, "invalid product_id")
            product_id, qty, back = body["product_id"], parse_quantity(body.get("quantity")), None
        else:
            form = await form_data(request)
            product_id = form.get("product_id", "")
            qty = parse_quantity(form.get("quantity"))
            back = security.safe_path(form.get("back"), "/")
        if store().product_by_id(product_id) is None:
            raise HTTPException(404, "no such product")
        cart_id = request.cookies.get(settings.cart_cookie)
        new_cart = cart_id is None or cart_id not in store().carts
        if new_cart:
            cart_id = store().new_cart()
        assert cart_id is not None
        cart = store().carts[cart_id]
        cart[product_id] = min(99, cart.get(product_id, 0) + qty)
        response: Response = (
            see_other(back) if back is not None else JSONResponse(store().cart_json(cart_id, lang))
        )
        if new_cart:
            security.set_cookie(response, settings, settings.cart_cookie, cart_id)
        return response

    @app.post("/api/cart/items/{product_id}/remove")
    async def remove_from_cart(product_id: str, request: Request) -> Response:
        form = await form_data(request)
        cart = store().carts.get(request.cookies.get(settings.cart_cookie, ""))
        if cart is not None:
            cart.pop(product_id, None)
        return see_other(security.safe_path(form.get("back"), "/"))

    # ── orders and payments ──────────────────────────────────────────────
    @app.post("/api/checkout")
    async def checkout(request: Request) -> Response:
        lang = form_lang(await form_data(request))
        user = current_user(request)
        if user is None:
            return see_other(f"/{lang}/login?next={quote(f'/{lang}/cart', safe='')}")
        cart_id = request.cookies.get(settings.cart_cookie)
        if not cart_id or not store().carts.get(cart_id):
            return see_other(f"/{lang}/cart?error=empty")
        order = store().create_order(user["id"], cart_id, lang)
        return see_other(f"/api/fake-pay/{order.id}?lang={lang}")

    @app.get("/api/orders")
    def list_orders(request: Request) -> dict[str, Any]:
        user = current_user(request)
        if user is None:
            raise HTTPException(401, "not signed in")
        mine = [o for o in store().orders.values() if o.user_id == user["id"]]
        mine.sort(key=lambda o: o.created_at, reverse=True)
        return {"items": [order_json(o) for o in mine]}

    @app.get("/api/orders/{order_id}")
    def get_order(order_id: str, request: Request) -> dict[str, Any]:
        user = current_user(request)
        if user is None:
            raise HTTPException(401, "not signed in")
        order = store().orders.get(order_id)
        if order is None or order.user_id != user["id"]:
            raise HTTPException(404, "no such order")
        return order_json(order)

    @app.get("/api/fake-pay/{order_id}", response_class=HTMLResponse)
    def fake_pay_page(order_id: str, lang: LangQuery) -> HTMLResponse:
        order = store().orders.get(order_id)
        if order is None:
            raise HTTPException(404, "no such order")
        pay, cancel, heading = (
            ("Zapłać", "Anuluj", "Udawany operator płatności")
            if lang == "pl"
            else ("Pay", "Cancel", "Fake payment provider")
        )
        amount = f"{order.total_minor / 100:.2f} PLN"
        oid = html.escape(order.id)
        page = f"""<!doctype html>
<html lang="{lang}"><head><meta charset="utf-8"><title>{heading}</title></head>
<body><h1>{heading}</h1><p id="amount">{amount}</p>
<form method="post" action="/api/fake-pay/{oid}">
<input type="hidden" name="lang" value="{lang}">
<button id="pay" name="action" value="pay">{pay}</button>
<button id="cancel" name="action" value="cancel">{cancel}</button>
</form></body></html>"""
        return HTMLResponse(page)

    def apply_payment_event(body: bytes, signature: str | None) -> None:
        if not security.signature_valid(body, signature, settings.webhook_secret):
            raise HTTPException(400, "invalid signature")
        try:
            event = json.loads(body)
        except ValueError:
            raise HTTPException(400, "invalid JSON") from None
        if not isinstance(event, dict) or event.get("status") not in ("paid", "cancelled"):
            raise HTTPException(400, "invalid event")
        order = store().orders.get(str(event.get("order_id")))
        if order is None:
            raise HTTPException(404, "no such order")
        if order.status == "pending":  # repeated events change nothing
            order.status = event["status"]

    @app.post("/api/fake-pay/{order_id}")
    async def fake_pay_decision(order_id: str, request: Request) -> Response:
        form = await form_data(request)
        lang = form_lang(form)
        if form.get("action") not in ("pay", "cancel"):
            raise HTTPException(400, "invalid action")
        if order_id not in store().orders:
            raise HTTPException(404, "no such order")
        # What the provider would POST to /api/webhooks/payments, signed.
        status = "paid" if form["action"] == "pay" else "cancelled"
        body = json.dumps({"order_id": order_id, "status": status}).encode()
        apply_payment_event(body, security.sign(body, settings.webhook_secret))
        return see_other(f"/{lang}/checkout/return?order={quote(order_id, safe='')}")

    @app.post("/api/webhooks/payments", status_code=204)
    async def payment_webhook(request: Request) -> Response:
        apply_payment_event(await request.body(), request.headers.get("x-signature"))
        return Response(status_code=204)

    # ── test support (not part of the contract) ──────────────────────────
    if settings.test_endpoints:

        @app.post("/api/__test/reset", status_code=204)
        def reset() -> Response:
            app.state.store = Store.load()
            return Response(status_code=204)

    @app.get("/healthz", include_in_schema=False)
    def healthz() -> dict[str, str]:
        return {"status": "ok"}

    return app


app = create_app()
