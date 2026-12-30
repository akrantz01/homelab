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

resource "aws_iam_role" "plan" {
  provider = aws.identity

  name        = "HomelabEnvironmentPlan"
  description = "The role assumed by the plan environment in the ${data.github_repository.source.full_name} GitHub repository"

  assume_role_policy = data.aws_iam_policy_document.plan_trust.json
}

resource "aws_iam_role_policy" "plan" {
  provider = aws.identity

  name   = "PlanAccess"
  role   = aws_iam_role.plan.name
  policy = data.aws_iam_policy_document.plan.json
}

resource "aws_iam_role" "plan_access" {
  provider = aws.identity

  name        = "PlanAccessRole"
  description = "Read-only access for the plan environment's role in the identity account"

  assume_role_policy = data.aws_iam_policy_document.plan_access_trust.json
}

resource "aws_iam_role_policy_attachments_exclusive" "plan_access" {
  provider = aws.identity

  role_name   = aws_iam_role.plan_access.name
  policy_arns = [data.aws_iam_policy.read_only_access.arn]
}

data "aws_iam_policy" "read_only_access" {
  provider = aws.identity

  name = "ReadOnlyAccess"
}

resource "github_actions_environment_variable" "plan_role" {
  repository = data.github_repository.source.name

  environment   = var.github_environments.plan
  variable_name = "AWS_ROLE_ARN"
  value         = aws_iam_role.plan.arn
}
