locals {
  terraform_apply_subject = "repo:${data.github_repository.source.full_name}:environment:${github_repository_environment.production.environment}"
  terraform_plan_subject  = "repo:${data.github_repository.source.full_name}:ref:refs/heads/*"
}

data "github_repository" "source" {
  name = "homelab"
}

resource "github_repository_environment" "production" {
  repository  = data.github_repository.source.name
  environment = "production"

  can_admins_bypass = false

  deployment_branch_policy {
    protected_branches     = true
    custom_branch_policies = false
  }
}

resource "github_actions_variable" "tailscale_client_id" {
  repository = data.github_repository.source.name

  variable_name = "TAILSCALE_OAUTH_CLIENT_ID"
  value         = tailscale_federated_identity.plan.id
}

resource "github_actions_variable" "tailscale_audience" {
  repository = data.github_repository.source.name

  variable_name = "TAILSCALE_AUDIENCE"
  value         = tailscale_federated_identity.plan.audience
}

resource "github_actions_variable" "aws_role" {
  repository = data.github_repository.source.name

  variable_name = "AWS_ROLE_ARN"
  value         = aws_iam_role.plan.arn
}

resource "github_actions_environment_variable" "tailscale_client_id" {
  repository = data.github_repository.source.name

  environment   = github_repository_environment.production.environment
  variable_name = "TAILSCALE_OAUTH_CLIENT_ID"
  value         = tailscale_federated_identity.apply.id
}

resource "github_actions_environment_variable" "tailscale_audience" {
  repository = data.github_repository.source.name

  environment   = github_repository_environment.production.environment
  variable_name = "TAILSCALE_AUDIENCE"
  value         = tailscale_federated_identity.apply.audience
}

resource "github_actions_environment_variable" "aws_role" {
  repository = data.github_repository.source.name

  environment   = github_repository_environment.production.environment
  variable_name = "AWS_ROLE_ARN"
  value         = aws_iam_role.apply.arn
}

resource "github_actions_variable" "gcp_workload_identity_provider" {
  repository = data.github_repository.source.name

  variable_name = "GCP_WORKLOAD_IDENTITY_PROVIDER"
  value         = google_iam_workload_identity_pool_provider.homelab.name
}

resource "github_actions_variable" "gcp_service_account" {
  repository = data.github_repository.source.name

  variable_name = "GCP_SERVICE_ACCOUNT"
  value         = google_service_account.plan.email
}

resource "github_actions_environment_variable" "gcp_service_account" {
  repository = data.github_repository.source.name

  environment   = github_repository_environment.production.environment
  variable_name = "GCP_SERVICE_ACCOUNT"
  value         = google_service_account.apply.email
}

resource "github_actions_secret" "cloudflare_api_token" {
  repository = data.github_repository.source.name

  secret_name = "CLOUDFLARE_API_TOKEN"
  value       = cloudflare_account_token.plan.value
}

resource "github_actions_environment_secret" "cloudflare_api_token" {
  repository = data.github_repository.source.name

  environment = github_repository_environment.production.environment
  secret_name = "CLOUDFLARE_API_TOKEN"
  value       = cloudflare_account_token.apply.value
}
