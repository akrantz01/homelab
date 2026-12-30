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
    role_arn = "arn:aws:iam::${module.identity.id}:role/${var.aws_assume_role_name}"
  }

  default_tags {
    tags = var.aws_default_tags
  }
}

module "identity" {
  source = "../../../modules/aws-account"

  name      = "Identity"
  email_tag = "identity"
  parent_id = var.aws_organization_root_id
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

  assume_role_policy = data.aws_iam_policy_document.trust["plan"].json
}

resource "aws_iam_role_policy" "plan" {
  provider = aws.identity

  name   = "PlanAccess"
  role   = aws_iam_role.plan.name
  policy = data.aws_iam_policy_document.plan.json
}

module "plan_access_role" {
  source = "../../../modules/aws-access-role"

  providers = {
    aws = aws.identity
  }

  environment      = "plan"
  trusted_role_arn = aws_iam_role.plan.arn
}

resource "github_actions_environment_variable" "plan_role" {
  repository = data.github_repository.source.name

  environment   = var.github_environments.plan
  variable_name = "AWS_ROLE_ARN"
  value         = aws_iam_role.plan.arn
}

locals {
  tiers = toset(["platform", "applications"])
}

resource "aws_iam_role" "tier" {
  provider = aws.identity
  for_each = local.tiers

  name        = "HomelabEnvironment${title(each.key)}"
  description = "The role assumed by the ${var.github_environments[each.key]} environment in the ${data.github_repository.source.full_name} GitHub repository"

  assume_role_policy = data.aws_iam_policy_document.trust[each.key].json
}

resource "aws_iam_role_policy" "tier" {
  provider = aws.identity
  for_each = local.tiers

  name   = "${title(each.key)}Access"
  role   = aws_iam_role.tier[each.key].name
  policy = data.aws_iam_policy_document.tier[each.key].json
}

resource "github_actions_environment_variable" "tier_role" {
  for_each = local.tiers

  repository = data.github_repository.source.name

  environment   = var.github_environments[each.key]
  variable_name = "AWS_ROLE_ARN"
  value         = aws_iam_role.tier[each.key].arn
}
