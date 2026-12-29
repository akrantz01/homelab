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
  email = format(var.aws_account_email, "terraform-state")

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [email, tags]
  }
}

module "state_role" {
  source = "../modules/aws-account-role"

  account_id = aws_organizations_account.state.id
}
