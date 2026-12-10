from tests.conftest import TestClient


def test_home_page_in_both_languages(client: TestClient, check) -> None:
    for lang in ("pl", "en"):
        r = client.get("/api/pages/home", params={"lang": lang})
        assert r.status_code == 200
        check(r.json(), "HomePage")
    assert (
        client.get("/api/pages/home", params={"lang": "pl"}).json()["title"].startswith("Rzemiosło")
    )


def test_unknown_language_is_400(client: TestClient, check) -> None:
    r = client.get("/api/products", params={"lang": "de"})
    assert r.status_code == 400
    check(r.json(), "Error")


def test_products_and_alternates(client: TestClient, check) -> None:
    items = client.get("/api/products", params={"lang": "en"}).json()["items"]
    check({"items": items}, "ProductList")
    assert {p["kind"] for p in items} == {"physical", "made_to_order", "device", "course"}
    r = client.get("/api/products/green-tea", params={"lang": "en"})
    check(r.json(), "Product")
    assert r.json()["alternates"] == {"pl": "herbata-zielona", "en": "green-tea"}
    # A Polish slug is not found in English.
    assert client.get("/api/products/herbata-zielona", params={"lang": "en"}).status_code == 404


def test_posts_are_newest_first(client: TestClient, check) -> None:
    r = client.get("/api/posts", params={"lang": "pl"})
    check(r.json(), "PostList")
    dates = [p["published_at"] for p in r.json()["items"]]
    assert dates == sorted(dates, reverse=True)
    post = client.get("/api/posts/czym-jest-glazura", params={"lang": "pl"})
    check(post.json(), "Post")
    assert client.get("/api/posts/nope", params={"lang": "pl"}).status_code == 404
