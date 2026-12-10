"""Generated requests against every read-only operation of the contract.

Schemathesis builds requests from contract/openapi.yaml (valid and invalid
parameters) and checks that each response uses a documented status code and
matches the documented schema. The POST flows are covered by the other tests,
which validate their responses against the same schemas.
"""

from __future__ import annotations

import schemathesis
from hypothesis import HealthCheck, settings

from gateway_stub.app import create_app
from tests.conftest import CONTRACT, TEST_SETTINGS

schema = schemathesis.openapi.from_path(CONTRACT)
schema.app = create_app(TEST_SETTINGS)


@schema.include(method="GET").parametrize()
@settings(max_examples=25, deadline=None, suppress_health_check=list(HealthCheck))
def test_read_operations_follow_the_contract(case: schemathesis.Case) -> None:
    case.call_and_validate()
