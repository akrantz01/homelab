locals {
  terraform_accounts_subject = "repo:${data.github_repository.source.full_name}:environment:${github_repository_environment.accounts.environment}"

  github_environments = {
    plan     = github_repository_environment.plan.environment
    accounts = github_repository_environment.accounts.environment
  }
  github_variables = {
    TAILSCALE_OAUTH_CLIENT_ID = {
      accounts = tailscale_federated_identity.accounts.id
    }
    TAILSCALE_AUDIENCE = {
      accounts = tailscale_federated_identity.accounts.audience
    }
    AWS_ROLE_ARN = {
      accounts = aws_iam_role.accounts.arn
    }
    GCP_WORKLOAD_IDENTITY_PROVIDER = {
      accounts = google_iam_workload_identity_pool_provider.homelab.name
    }
    GCP_SERVICE_ACCOUNT = {
      accounts = google_service_account.accounts.email
    }
    B2_APPLICATION_KEY_ID = {
      accounts = b2_application_key.accounts.application_key_id
    }
  }
  github_secrets = {
    B2_APPLICATION_KEY = {
      accounts = b2_application_key.accounts.application_key
    }
  }

  github_variables_forwarded = merge([
    for environment, variables in var.forwarded_action_variables :
    {
      for name, value in variables :
      "${environment}/${name}" => { environment = environment, name = name, value = value }
    }
  ]...)
  github_secrets_forwarded = merge([
    for environment, variables in var.forwarded_action_secrets :
    {
      for name, value in variables :
      "${environment}/${name}" => { environment = environment, name = name, value = value }
    }
  ]...)
}

data "github_repository" "source" {
  name = "homelab"
}

data "github_user" "owner" {
  username = var.github_owner
}

resource "github_repository_environment" "accounts" {
  repository  = data.github_repository.source.name
  environment = "accounts"

  can_admins_bypass = false

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }

  lifecycle {
    ignore_changes = [can_admins_bypass, deployment_branch_policy]
  }
}

resource "github_repository_environment_deployment_policy" "accounts" {
  repository     = data.github_repository.source.name
  environment    = github_repository_environment.accounts.environment
  branch_pattern = "main"

  lifecycle {
    ignore_changes = [branch_pattern]
  }
}

resource "github_repository_environment" "plan" {
  repository  = data.github_repository.source.name
  environment = "plan"
}

resource "github_actions_environment_variable" "tailscale_client_id" {
  for_each   = local.github_variables.TAILSCALE_OAUTH_CLIENT_ID
  repository = data.github_repository.source.name

  environment   = local.github_environments[each.key]
  variable_name = "TAILSCALE_OAUTH_CLIENT_ID"
  value         = each.value
}

resource "github_actions_environment_variable" "tailscale_audience" {
  for_each   = local.github_variables.TAILSCALE_AUDIENCE
  repository = data.github_repository.source.name

  environment   = local.github_environments[each.key]
  variable_name = "TAILSCALE_AUDIENCE"
  value         = each.value
}

resource "github_actions_environment_variable" "aws_role" {
  for_each   = local.github_variables.AWS_ROLE_ARN
  repository = data.github_repository.source.name

  environment   = local.github_environments[each.key]
  variable_name = "AWS_ROLE_ARN"
  value         = each.value
}

resource "github_actions_environment_variable" "gcp_workload_identity_provider" {
  for_each   = local.github_variables.GCP_WORKLOAD_IDENTITY_PROVIDER
  repository = data.github_repository.source.name

  environment   = local.github_environments[each.key]
  variable_name = "GCP_WORKLOAD_IDENTITY_PROVIDER"
  value         = each.value
}

resource "github_actions_environment_variable" "gcp_service_account" {
  for_each   = local.github_variables.GCP_SERVICE_ACCOUNT
  repository = data.github_repository.source.name

  environment   = local.github_environments[each.key]
  variable_name = "GCP_SERVICE_ACCOUNT"
  value         = each.value
}

resource "github_actions_environment_variable" "b2_application_key_id" {
  for_each   = local.github_variables.B2_APPLICATION_KEY_ID
  repository = data.github_repository.source.name

  environment   = local.github_environments[each.key]
  variable_name = "B2_APPLICATION_KEY_ID"
  value         = each.value
}

resource "github_actions_environment_secret" "b2_application_key" {
  for_each   = local.github_secrets.B2_APPLICATION_KEY
  repository = data.github_repository.source.name

  environment = local.github_environments[each.key]
  secret_name = "B2_APPLICATION_KEY"
  value       = each.value
}

resource "github_actions_environment_variable" "forwarded" {
  for_each   = toset(keys(local.github_variables_forwarded))
  repository = data.github_repository.source.name

  environment   = local.github_variables_forwarded[each.key].environment
  variable_name = local.github_variables_forwarded[each.key].name
  value         = local.github_variables_forwarded[each.key].value
}

resource "github_actions_environment_secret" "forwarded" {
  for_each   = nonsensitive(toset(keys(local.github_secrets_forwarded)))
  repository = data.github_repository.source.name

  environment = nonsensitive(local.github_secrets_forwarded[each.key].environment)
  secret_name = nonsensitive(local.github_secrets_forwarded[each.key].name)
  value       = local.github_secrets_forwarded[each.key].value
}
