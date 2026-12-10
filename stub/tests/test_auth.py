from tests.conftest import SITE, TestClient, login


def test_login_sets_httponly_session_and_redirects(client: TestClient, check) -> None:
    r = login(client)
    assert r.status_code == 303
    assert r.headers["location"] == "/pl/account"
    cookie = r.headers["set-cookie"]
    assert cookie.startswith("session=")
    assert "HttpOnly" in cookie and "SameSite=lax" in cookie and "Path=/" in cookie
    me = client.get("/api/me")
    assert me.status_code == 200
    check(me.json(), "User")


def test_wrong_password_redirects_back_with_error(client: TestClient) -> None:
    r = login(client, password="wrong")
    assert r.status_code == 303
    assert r.headers["location"] == "/pl/login?next=%2Fpl%2Faccount&error=invalid"
    assert "set-cookie" not in r.headers
    assert client.get("/api/me").status_code == 401


def test_unavailable_and_slow_scenarios(client: TestClient) -> None:
    assert login(client, "down@example.com").headers["location"].endswith("error=unavailable")
    assert login(client, "slow@example.com").headers["location"] == "/pl/account"


def test_next_cannot_redirect_off_site(client: TestClient) -> None:
    for evil in ("https://evil.example/", "//evil.example/x", "/\\evil.example", "account"):
        r = client.post(
            "/api/auth/login",
            data={"email": "demo@example.com", "password": "demo1234", "lang": "en", "next": evil},
        )
        assert r.headers["location"] == "/en/account", evil


def test_logout_clears_session(client: TestClient) -> None:
    login(client)
    r = client.post("/api/auth/logout", data={"lang": "en"})
    assert r.status_code == 303 and r.headers["location"] == "/en"
    assert client.get("/api/me").status_code == 401


def test_cross_site_post_is_refused(client: TestClient, check) -> None:
    r = client.post(
        "/api/auth/login",
        data={"email": "demo@example.com", "password": "demo1234", "lang": "pl"},
        headers={"Origin": "https://evil.example"},
    )
    assert r.status_code == 403
    check(r.json(), "Error")
    ok = client.post(
        "/api/auth/login",
        data={"email": "demo@example.com", "password": "demo1234", "lang": "pl"},
        headers={"Origin": SITE},
    )
    assert ok.status_code == 303
