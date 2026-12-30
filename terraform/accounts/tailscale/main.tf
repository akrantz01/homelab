terraform {
  required_providers {
    github = {
      source  = "integrations/github"
      version = "6.13.0"
    }
    tailscale = {
      source  = "tailscale/tailscale"
      version = "0.30.0"
    }
  }
}

locals {
  scopes = {
    platform = ["feature_settings", "networking_settings", "policy_file"]
    plan     = ["all:read"]
  }
}

data "github_repository" "source" {
  name = "homelab"
}

data "github_user" "owner" {
  username = var.github_owner
}

resource "tailscale_federated_identity" "environment" {
  for_each = local.scopes

  description = "GitHub Actions - ${var.github_owner} homelab - ${var.github_environments[each.key]}"
  scopes      = each.value

  issuer  = "https://token.actions.githubusercontent.com"
  subject = "repo:${data.github_repository.source.full_name}:environment:${var.github_environments[each.key]}"
  custom_claim_rules = {
    repository_id       = data.github_repository.source.repo_id
    repository_owner_id = data.github_user.owner.id
  }
}

resource "github_actions_environment_variable" "client_id" {
  for_each   = local.scopes
  repository = data.github_repository.source.name

  environment   = var.github_environments[each.key]
  variable_name = "TAILSCALE_OAUTH_CLIENT_ID"
  value         = tailscale_federated_identity.environment[each.key].id
}

resource "github_actions_environment_variable" "audience" {
  for_each   = local.scopes
  repository = data.github_repository.source.name

  environment   = var.github_environments[each.key]
  variable_name = "TAILSCALE_AUDIENCE"
  value         = tailscale_federated_identity.environment[each.key].audience
}
