"""In-memory data of the stub: catalog, users, sessions, carts, and orders.

Nothing is persisted. Restarting the process, or POST /api/__test/reset,
returns everything to the seed data in data/catalog.json.
"""

from __future__ import annotations

import json
import secrets
from dataclasses import dataclass, field
from datetime import UTC, datetime
from pathlib import Path
from typing import Any

DATA_FILE = Path(__file__).parent / "data" / "catalog.json"
LANGS = ("pl", "en")
CURRENCY = "PLN"


@dataclass
class Order:
    id: str
    user_id: str
    status: str
    lines: list[dict[str, Any]]
    total_minor: int
    created_at: str


@dataclass
class Store:
    catalog: dict[str, Any]
    sessions: dict[str, str] = field(default_factory=dict)  # token -> user id
    carts: dict[str, dict[str, int]] = field(default_factory=dict)  # cart id -> product id -> qty
    orders: dict[str, Order] = field(default_factory=dict)

    @staticmethod
    def load() -> Store:
        return Store(catalog=json.loads(DATA_FILE.read_text(encoding="utf-8")))

    # ── catalog ───────────────────────────────────────────────────────────
    @property
    def products(self) -> list[dict[str, Any]]:
        return self.catalog["products"]

    def product_by_id(self, product_id: str) -> dict[str, Any] | None:
        return next((p for p in self.products if p["id"] == product_id), None)

    def product_by_slug(self, slug: str, lang: str) -> dict[str, Any] | None:
        return next((p for p in self.products if p["slug"][lang] == slug), None)

    def posts_sorted(self) -> list[dict[str, Any]]:
        return sorted(self.catalog["posts"], key=lambda p: p["published_at"], reverse=True)

    def post_by_slug(self, slug: str, lang: str) -> dict[str, Any] | None:
        return next((p for p in self.catalog["posts"] if p["slug"][lang] == slug), None)

    # ── users and sessions ────────────────────────────────────────────────
    def user_by_email(self, email: str) -> dict[str, Any] | None:
        email = email.strip().lower()
        return next((u for u in self.catalog["users"] if u["email"] == email), None)

    def user_by_id(self, user_id: str) -> dict[str, Any] | None:
        return next((u for u in self.catalog["users"] if u["id"] == user_id), None)

    def create_session(self, user_id: str) -> str:
        token = secrets.token_urlsafe(32)
        self.sessions[token] = user_id
        return token

    def user_for_session(self, token: str | None) -> dict[str, Any] | None:
        if not token or token not in self.sessions:
            return None
        return self.user_by_id(self.sessions[token])

    # ── carts ─────────────────────────────────────────────────────────────
    def new_cart(self) -> str:
        cart_id = secrets.token_urlsafe(24)
        self.carts[cart_id] = {}
        return cart_id

    def cart_lines(self, cart_id: str | None, lang: str) -> list[dict[str, Any]]:
        lines = []
        for product_id, qty in (self.carts.get(cart_id or "") or {}).items():
            product = self.product_by_id(product_id)
            if product is None:
                continue
            price = product["price_minor"]
            lines.append(
                {
                    "product_id": product_id,
                    "kind": product["kind"],
                    "slug": product["slug"][lang],
                    "name": product["name"][lang],
                    "quantity": qty,
                    "unit_price": money(price),
                    "line_total": money(price * qty),
                }
            )
        return lines

    def cart_json(self, cart_id: str | None, lang: str) -> dict[str, Any]:
        lines = self.cart_lines(cart_id, lang)
        return {
            "items": lines,
            "count": sum(line["quantity"] for line in lines),
            "total": money(sum(line["line_total"]["amount_minor"] for line in lines)),
        }

    # ── orders ────────────────────────────────────────────────────────────
    def create_order(self, user_id: str, cart_id: str, lang: str) -> Order:
        lines = self.cart_lines(cart_id, lang)
        order = Order(
            id="o-" + secrets.token_hex(6),
            user_id=user_id,
            status="pending",
            lines=lines,
            total_minor=sum(line["line_total"]["amount_minor"] for line in lines),
            created_at=now_iso(),
        )
        self.orders[order.id] = order
        self.carts[cart_id] = {}
        return order


def money(amount_minor: int) -> dict[str, Any]:
    return {"amount_minor": amount_minor, "currency": CURRENCY}


def now_iso() -> str:
    return datetime.now(UTC).replace(microsecond=0).isoformat().replace("+00:00", "Z")


def order_json(order: Order) -> dict[str, Any]:
    return {
        "id": order.id,
        "status": order.status,
        "items": order.lines,
        "total": money(order.total_minor),
        "created_at": order.created_at,
    }
