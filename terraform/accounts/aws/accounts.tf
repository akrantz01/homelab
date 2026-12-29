import {
  to = aws_organizations_account.management
  id = var.aws_management_account_id
}

resource "aws_organizations_account" "management" {
  name      = "Management"
  email     = "admin@krantz.dev"
  parent_id = local.root_id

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
  parent_id = local.root_id

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [email]
  }
}

resource "aws_organizations_account" "identity" {
  name      = "Identity"
  email     = format(var.aws_account_email, "identity")
  parent_id = local.root_id

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [email]
  }
}

module "identity_role" {
  source = "../../modules/aws-account-role"

  account_id = aws_organizations_account.identity.id
}

resource "aws_organizations_account" "tailfed" {
  name      = "Tailfed"
  email     = format(var.aws_account_email, "project-tailfed")
  parent_id = aws_organizations_organizational_unit.projects.id

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [email]
  }
}

module "tailfed_role" {
  source = "../../modules/aws-account-role"

  account_id = aws_organizations_account.tailfed.id
}
