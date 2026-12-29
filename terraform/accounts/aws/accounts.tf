import {
  to = aws_organizations_account.management
  id = var.aws_management_account_id
}

resource "aws_organizations_account" "management" {
  name      = "Management"
  email     = "admin@krantz.dev"
  parent_id = aws_organizations_organization.organization.roots[0].id

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [email]
  }
}

import {
  to = aws_organizations_account.state
  id = var.aws_state_account_id
}

resource "aws_organizations_account" "state" {
  name      = "TerraformState"
  email     = format(var.aws_account_email, "terraform-state")
  parent_id = aws_organizations_organization.organization.roots[0].id

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [email]
  }
}

resource "aws_organizations_account" "identity" {
  name      = "Identity"
  email     = format(var.aws_account_email, "identity")
  parent_id = aws_organizations_organization.organization.roots[0].id

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [email]
  }
}

module "identity_role" {
  source = "../../modules/aws-account-role"

  account_id = aws_organizations_account.identity.id
}
