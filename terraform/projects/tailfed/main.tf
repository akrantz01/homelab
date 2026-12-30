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

module "project" {
  source = "../../modules/project/core"

  providers = {
    aws    = aws
    github = github
  }

  repository = "tailfed"
  refs       = ["refs/heads/main", "refs/tags/*"]

  state_bucket             = var.state_bucket
  state_encryption_key_arn = var.state_encryption_key_arn
}

module "aws" {
  source = "../../modules/project/aws"

  project = module.project

  policy_arns = [data.aws_iam_policy.administrator_access.arn]
}

data "aws_iam_policy" "administrator_access" {
  name = "AdministratorAccess"
}
