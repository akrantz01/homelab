import {
  to = aws_organizations_organization.organization
  id = var.aws_organization_id
}

resource "aws_organizations_organization" "organization" {
  feature_set = "ALL"

  lifecycle {
    ignore_changes = [aws_service_access_principals, enabled_policy_types]
  }
}

resource "aws_organizations_account" "state" {
  name  = "TerraformState"
  email = "admin+aws.terraform-state@krantz.dev"

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [email, tags]
  }
}

resource "time_sleep" "state" {
  create_duration = "60s"

  triggers = {
    account_id = aws_organizations_account.state.id
  }
}
