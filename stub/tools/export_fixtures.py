"""Write the stub's real responses as JSON fixtures for the Dart tests.

The site's tests read these files instead of calling a running stub, so they
test against exactly what the gateway sends. Values that change on every run
(order ids, timestamps) are replaced with fixed ones.

Usage (from stub/):
    uv run python tools/export_fixtures.py          # write the fixtures
    uv run python tools/export_fixtures.py --check  # only compare; exit 1 if stale

Exit codes: 0 up to date / written, 1 stale (with --check).
Used by: scripts/check_contract.sh (with --check).
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from typing import Any

from fastapi.testclient import TestClient

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "stub"))

from gateway_stub.app import create_app  # noqa: E402
from gateway_stub.settings import Settings  # noqa: E402

OUT = ROOT / "app" / "jaspr" / "test" / "fixtures"
FIXED_ORDER_ID = "o-fixture"
FIXED_TIME = "2026-12-01T10:00:00Z"

SETTINGS = Settings(
    allowed_origins=frozenset({"http://localhost:8080"}),
    secure_cookies=False,
    webhook_secret="fixture-secret",  # noqa: S106 - not a real secret
    slow_login_seconds=0,
    test_endpoints=False,
)


def _normalize(value: Any, order_ids: dict[str, str]) -> Any:
    if isinstance(value, dict):
        out = {}
        for k, v in value.items():
            if k == "created_at":
                out[k] = FIXED_TIME
            elif k == "id" and isinstance(v, str) and v in order_ids:
                out[k] = order_ids[v]
            else:
                out[k] = _normalize(v, order_ids)
        return out
    if isinstance(value, list):
        return [_normalize(v, order_ids) for v in value]
    return value


def collect() -> dict[str, Any]:
    c = TestClient(create_app(SETTINGS), follow_redirects=False)
    fx: dict[str, Any] = {}
    for lang in ("pl", "en"):
        fx[f"home_{lang}"] = c.get("/api/pages/home", params={"lang": lang}).json()
        fx[f"products_{lang}"] = c.get("/api/products", params={"lang": lang}).json()
        fx[f"posts_{lang}"] = c.get("/api/posts", params={"lang": lang}).json()
    fx["product_pl"] = c.get("/api/products/herbata-zielona", params={"lang": "pl"}).json()
    fx["product_en"] = c.get("/api/products/green-tea", params={"lang": "en"}).json()
    fx["product_made_to_order_pl"] = c.get(
        "/api/products/kubek-na-zamowienie", params={"lang": "pl"}
    ).json()
    fx["post_pl"] = c.get("/api/posts/czym-jest-glazura", params={"lang": "pl"}).json()
    fx["post_en"] = c.get("/api/posts/what-is-a-glaze", params={"lang": "en"}).json()
    fx["error_not_found"] = c.get("/api/products/nope", params={"lang": "pl"}).json()
    fx["error_unauthorized"] = c.get("/api/me").json()
    fx["cart_empty"] = c.get("/api/cart", params={"lang": "pl"}).json()

    c.post(
        "/api/auth/login",
        data={"email": "demo@example.com", "password": "demo1234", "lang": "pl"},
    )
    fx["me"] = c.get("/api/me").json()
    c.post("/api/cart/items", json={"product_id": "p-tea", "quantity": 2})
    fx["cart_pl"] = c.post(
        "/api/cart/items?lang=pl", json={"product_id": "p-course", "quantity": 1}
    ).json()
    location = c.post("/api/checkout", data={"lang": "pl"}).headers["location"]
    order_id = location.split("/")[3].split("?")[0]
    c.post(f"/api/fake-pay/{order_id}", data={"action": "pay", "lang": "pl"})
    order_ids = {order_id: FIXED_ORDER_ID}
    fx["order_paid"] = _normalize(c.get(f"/api/orders/{order_id}").json(), order_ids)
    fx["orders"] = _normalize(c.get("/api/orders").json(), order_ids)
    return fx


def render(data: Any) -> str:
    return json.dumps(data, ensure_ascii=False, indent=2, sort_keys=True) + "\n"


def main() -> int:
    parser = argparse.ArgumentParser(description="Export the stub responses as Dart test fixtures.")
    parser.add_argument("--check", action="store_true", help="compare only; exit 1 if stale")
    args = parser.parse_args()
    fixtures = collect()
    stale = []
    expected_files = {f"{name}.json" for name in fixtures}
    for name, data in fixtures.items():
        path = OUT / f"{name}.json"
        text = render(data)
        if path.exists() and path.read_text(encoding="utf-8") == text:
            continue
        stale.append(path)
        if not args.check:
            OUT.mkdir(parents=True, exist_ok=True)
            path.write_text(text, encoding="utf-8")
    extra = sorted(p for p in OUT.glob("*.json") if p.name not in expected_files)
    if args.check:
        for path in stale:
            print(f"ERROR: stale fixture {path.relative_to(ROOT)}", file=sys.stderr)
        for path in extra:
            rel = path.relative_to(ROOT)
            print(f"ERROR: fixture not produced by the stub {rel}", file=sys.stderr)
        if stale or extra:
            print("Run: cd stub && uv run python tools/export_fixtures.py", file=sys.stderr)
            return 1
        print(f"Fixtures up to date ({len(fixtures)} files).")
        return 0
    for path in extra:
        path.unlink()
    print(f"Wrote {len(stale)} of {len(fixtures)} fixtures to {OUT.relative_to(ROOT)}.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
