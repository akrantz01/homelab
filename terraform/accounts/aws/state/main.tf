terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}

import {
  to = module.state.aws_organizations_account.this
  id = var.aws_state_account_id
}

module "state" {
  source = "../../../modules/aws-account"

  name      = "TerraformState"
  email_tag = "terraform-state"
  parent_id = var.aws_organization_root_id
}

provider "aws" {
  alias  = "state"
  region = var.aws_region

  assume_role {
    role_arn = "arn:aws:iam::${module.state.id}:role/${var.aws_assume_role_name}"
  }

  default_tags {
    tags = var.aws_default_tags
  }
}

module "plan_access_role" {
  source = "../../../modules/aws-access-role"

  providers = {
    aws = aws.state
  }

  environment      = "plan"
  trusted_role_arn = var.aws_plan_role_arn
}
