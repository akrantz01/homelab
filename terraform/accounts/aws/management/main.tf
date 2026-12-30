terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}

import {
  to = aws_organizations_account.management
  id = var.aws_management_account_id
}

resource "aws_organizations_account" "management" {
  name      = "Management"
  email     = "admin@krantz.dev"
  parent_id = var.aws_organization_root_id

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [email]
  }
}

module "plan_access_role" {
  source = "../../../modules/aws-access-role"

  environment      = "plan"
  trusted_role_arn = var.aws_plan_role_arn
}
