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

module "tailfed" {
  source = "../../../modules/aws-account"

  name      = "Tailfed"
  email_tag = "project-tailfed"
  parent_id = aws_organizations_organizational_unit.projects.id
}

provider "aws" {
  alias  = "tailfed"
  region = var.aws_region

  assume_role {
    role_arn = "arn:aws:iam::${module.tailfed.id}:role/${var.aws_assume_role_name}"
  }

  default_tags {
    tags = var.aws_default_tags
  }
}

module "tailfed_plan_access_role" {
  source = "../../../modules/aws-access-role"

  providers = {
    aws = aws.tailfed
  }

  environment      = "plan"
  trusted_role_arn = var.aws_plan_role_arn
}
