terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
    github = {
      source  = "integrations/github"
      version = "6.13.0"
    }
  }
}

provider "aws" {
  alias  = "project"
  region = var.aws_region

  assume_role {
    role_arn = var.aws_account_role_arn
  }

  default_tags {
    tags = var.aws_default_tags
  }
}

module "project" {
  source = "../../modules/project/core"

  providers = {
    aws    = aws.project
    github = github
  }

  repository = "tailfed"
  refs       = ["refs/heads/main", "refs/tags/*"]

  state_bucket             = var.state_bucket
  state_encryption_key_arn = var.state_encryption_key_arn
}

module "aws" {
  source = "../../modules/project/aws"

  providers = {
    aws = aws.project
  }

  project = module.project

  policy_arns = [data.aws_iam_policy.administrator_access.arn]
}

data "aws_iam_policy" "administrator_access" {
  provider = aws.project

  name = "AdministratorAccess"
}
