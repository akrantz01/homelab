terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}

import {
  to = aws_organizations_account.state
  id = var.aws_state_account_id
}

resource "aws_organizations_account" "state" {
  name      = "TerraformState"
  email     = format(var.aws_account_email, "terraform-state")
  parent_id = var.aws_organization_root_id

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [email]
  }
}

module "state_role" {
  source = "../../../modules/aws-account-role"

  account_id = aws_organizations_account.state.id
}

provider "aws" {
  alias  = "state"
  region = var.aws_region

  assume_role {
    role_arn = module.state_role.arn
  }

  default_tags {
    tags = var.aws_default_tags
  }
}

module "plan_access_role" {
  source = "../../../modules/aws-plan-access-role"

  providers = {
    aws = aws.state
  }

  plan_role_arn = var.aws_plan_role_arn
}
