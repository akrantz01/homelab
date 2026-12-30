terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}

resource "aws_organizations_organizational_unit" "projects" {
  name      = "Projects"
  parent_id = var.aws_organization_root_id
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
  source = "../../../modules/aws-account-role"

  account_id = aws_organizations_account.tailfed.id
}

provider "aws" {
  alias  = "tailfed"
  region = var.aws_region

  assume_role {
    role_arn = module.tailfed_role.arn
  }

  default_tags {
    tags = var.aws_default_tags
  }
}

module "tailfed_plan_access_role" {
  source = "../../../modules/aws-plan-access-role"

  providers = {
    aws = aws.tailfed
  }

  plan_role_arn = var.aws_plan_role_arn
}
