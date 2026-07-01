# Unit Tests for tf-atom-db-instance-aws
#
# These tests use a mock AWS provider — no real AWS calls are made.
# Run with:      terraform test -test-directory=tests/unit
# Run verbose:   terraform test -test-directory=tests/unit -verbose
# Run specific:  terraform test -test-directory=tests/unit -run "creates_when_enabled"
#
# The enabled test uses `command = apply` so the mock provider materialises
# computed attributes (id/arn/endpoint/port); the disabled test uses `command =
# plan` because count=0 makes every output resolve to a plan-known null.

mock_provider "aws" {}

variables {
  # tf-label naming context
  namespace = "eg"
  stage     = "test"
  name      = "thing"

  # Module's own required inputs
  username = "dbadmin"

  # Deterministic sample values for a representative plan
  password = "example-Passw0rd!"
  db_name  = "appdb"
  port     = 5432
}

# ---------------------------------------------------------------------------
# Test: module provisions the DB instance with valid inputs (default enabled)
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = apply

  assert {
    condition     = output.id != null
    error_message = "Expected the module to create a DB instance (non-null id) when enabled"
  }

  assert {
    condition     = output.arn != null
    error_message = "Expected the created DB instance to expose a non-null arn when enabled"
  }

  assert {
    condition     = output.endpoint != null
    error_message = "Expected the created DB instance to expose a non-null connection endpoint when enabled"
  }
}

# ---------------------------------------------------------------------------
# Test: module creates nothing when disabled
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = output.arn == null
    error_message = "Expected no DB instance (null arn) when the module is disabled"
  }

  assert {
    condition     = output.id == null
    error_message = "Expected no DB instance (null id) when the module is disabled"
  }

  assert {
    condition     = output.endpoint == null
    error_message = "Expected no connection endpoint (null) when the module is disabled"
  }
}
