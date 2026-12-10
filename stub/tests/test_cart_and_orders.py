import json

from gateway_stub.security import sign
from tests.conftest import TestClient, login


def test_json_add_to_cart_sets_cart_cookie(client: TestClient, check) -> None:
    r = client.post("/api/cart/items?lang=en", json={"product_id": "p-tea", "quantity": 2})
    assert r.status_code == 200
    check(r.json(), "Cart")
    assert r.json()["count"] == 2
    assert r.json()["total"] == {"amount_minor": 5800, "currency": "PLN"}
    assert r.headers["set-cookie"].startswith("cart=")
    again = client.post("/api/cart/items", json={"product_id": "p-tea", "quantity": 1})
    assert again.json()["count"] == 3
    assert "set-cookie" not in again.headers


def test_form_add_and_remove(client: TestClient, check) -> None:
    r = client.post(
        "/api/cart/items", data={"product_id": "p-thermo", "quantity": "1", "back": "/pl/cart"}
    )
    assert r.status_code == 303 and r.headers["location"] == "/pl/cart"
    cart = client.get("/api/cart", params={"lang": "pl"}).json()
    check(cart, "Cart")
    assert cart["items"][0]["name"] == "Termometr Bluetooth"
    client.post("/api/cart/items/p-thermo/remove", data={"back": "/pl/cart"})
    assert client.get("/api/cart").json()["count"] == 0


def test_add_to_cart_validation(client: TestClient) -> None:
    assert (
        client.post("/api/cart/items", json={"product_id": "nope", "quantity": 1}).status_code
        == 404
    )
    for qty in (0, 100, "x", True):
        r = client.post("/api/cart/items", json={"product_id": "p-tea", "quantity": qty})
        assert r.status_code == 400, qty


def test_checkout_requires_login_and_items(client: TestClient) -> None:
    r = client.post("/api/checkout", data={"lang": "pl"})
    assert r.headers["location"] == "/pl/login?next=%2Fpl%2Fcart"
    login(client)
    r = client.post("/api/checkout", data={"lang": "pl"})
    assert r.headers["location"] == "/pl/cart?error=empty"


def _checkout(client: TestClient) -> str:
    login(client)
    client.post("/api/cart/items", json={"product_id": "p-course", "quantity": 1})
    r = client.post("/api/checkout", data={"lang": "en"})
    assert r.status_code == 303 and r.headers["location"].startswith("/api/fake-pay/")
    return r.headers["location"].split("/")[3].split("?")[0]


def test_full_payment_flow(client: TestClient, check) -> None:
    order_id = _checkout(client)
    assert client.get("/api/cart").json()["count"] == 0
    page = client.get(f"/api/fake-pay/{order_id}", params={"lang": "en"})
    assert page.status_code == 200 and "199.00 PLN" in page.text
    r = client.post(f"/api/fake-pay/{order_id}", data={"action": "pay", "lang": "en"})
    assert r.headers["location"] == f"/en/checkout/return?order={order_id}"
    order = client.get(f"/api/orders/{order_id}").json()
    check(order, "Order")
    assert order["status"] == "paid"
    orders = client.get("/api/orders").json()
    check(orders, "OrderList")
    assert [o["id"] for o in orders["items"]] == [order_id]


def test_cancelled_payment(client: TestClient) -> None:
    order_id = _checkout(client)
    client.post(f"/api/fake-pay/{order_id}", data={"action": "cancel", "lang": "en"})
    assert client.get(f"/api/orders/{order_id}").json()["status"] == "cancelled"


def test_webhook_signature_and_idempotency(client: TestClient) -> None:
    order_id = _checkout(client)
    body = json.dumps({"order_id": order_id, "status": "paid"}).encode()
    bad = client.post("/api/webhooks/payments", content=body, headers={"X-Signature": "00"})
    assert bad.status_code == 400
    good_headers = {"X-Signature": sign(body, "test-secret"), "Content-Type": "application/json"}
    assert (
        client.post("/api/webhooks/payments", content=body, headers=good_headers).status_code == 204
    )
    # A later "cancelled" event does not undo a paid order.
    late = json.dumps({"order_id": order_id, "status": "cancelled"}).encode()
    late_headers = {"X-Signature": sign(late, "test-secret"), "Content-Type": "application/json"}
    assert (
        client.post("/api/webhooks/payments", content=late, headers=late_headers).status_code == 204
    )
    assert client.get(f"/api/orders/{order_id}").json()["status"] == "paid"


def test_orders_are_private(client: TestClient) -> None:
    order_id = _checkout(client)
    other = TestClient(client.app, follow_redirects=False)
    assert other.get(f"/api/orders/{order_id}").status_code == 401
    assert other.get("/api/orders").status_code == 401


def test_reset_restores_seed_data(client: TestClient) -> None:
    _checkout(client)
    assert client.post("/api/__test/reset").status_code == 204
    assert client.get("/api/orders").status_code == 401
