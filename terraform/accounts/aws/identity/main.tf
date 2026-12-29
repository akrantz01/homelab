terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}

provider "aws" {
  alias  = "identity"
  region = var.aws_region

  assume_role {
    role_arn = module.identity_role.arn
  }

  default_tags {
    tags = var.aws_default_tags
  }
}

resource "aws_organizations_account" "identity" {
  name      = "Identity"
  email     = format(var.aws_account_email, "identity")
  parent_id = var.aws_organization_root_id

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [email]
  }
}

module "identity_role" {
  source = "../../../modules/aws-account-role"

  account_id = aws_organizations_account.identity.id
}

resource "aws_iam_openid_connect_provider" "github" {
  provider = aws.identity

  url = "https://token.actions.githubusercontent.com"

  client_id_list = ["sts.amazonaws.com"]
}
