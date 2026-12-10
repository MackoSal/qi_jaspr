"""Shared fixtures: a stub app with test settings and a contract validator."""

from __future__ import annotations

from pathlib import Path
from typing import Any

import pytest
import yaml
from fastapi.testclient import TestClient
from jsonschema import Draft202012Validator, FormatChecker
from referencing import Registry, Resource
from referencing.jsonschema import DRAFT202012

from gateway_stub.app import create_app
from gateway_stub.settings import Settings

CONTRACT = Path(__file__).resolve().parents[2] / "contract" / "openapi.yaml"
CONTRACT_URI = "urn:qi-jaspr:contract"
SITE = "http://localhost:8080"

TEST_SETTINGS = Settings(
    allowed_origins=frozenset({SITE}),
    secure_cookies=False,
    webhook_secret="test-secret",
    slow_login_seconds=0.01,
    test_endpoints=True,
)


@pytest.fixture
def client() -> TestClient:
    return TestClient(create_app(TEST_SETTINGS), follow_redirects=False)


@pytest.fixture(scope="session")
def contract() -> dict[str, Any]:
    return yaml.safe_load(CONTRACT.read_text(encoding="utf-8"))


@pytest.fixture(scope="session")
def check(contract: dict[str, Any]):
    """check(instance, "Cart") validates JSON against a contract schema."""
    registry = Registry().with_resource(
        CONTRACT_URI, Resource.from_contents(contract, default_specification=DRAFT202012)
    )

    def _check(instance: Any, schema_name: str) -> None:
        schema = {"$ref": f"{CONTRACT_URI}#/components/schemas/{schema_name}"}
        Draft202012Validator(schema, registry=registry, format_checker=FormatChecker()).validate(
            instance
        )

    return _check


def login(client: TestClient, email: str = "demo@example.com", password: str = "demo1234"):
    return client.post(
        "/api/auth/login",
        data={"email": email, "password": password, "lang": "pl", "next": "/pl/account"},
    )
