locals {
  tailscale_scopes = [
    "auth_keys",
    "devices:core:read",
    "federated_keys",
    "feature_settings",
    "networking_settings",
    "policy_file"
  ]
  tailscale_read_only_scopes = [for scope in local.tailscale_scopes : endswith(scope, ":read") ? scope : "${scope}:read"]

  tailscale_tags = ["tag:tailfed"]
}

resource "tailscale_federated_identity" "plan" {
  description = "GitHub Actions - akrantz01 homelab - plan"
  scopes      = local.tailscale_read_only_scopes
  tags        = local.tailscale_tags

  issuer  = "https://token.actions.githubusercontent.com"
  subject = local.terraform_plan_subject
}

resource "tailscale_federated_identity" "apply" {
  description = "GitHub Actions - akrantz01 homelab - apply"
  scopes      = local.tailscale_scopes
  tags        = local.tailscale_tags

  issuer  = "https://token.actions.githubusercontent.com"
  subject = local.terraform_apply_subject
}

resource "tailscale_federated_identity" "accounts" {
  description = "GitHub Actions - akrantz01 homelab - accounts"
  scopes = [
    "feature_settings",
    "federated_keys",
    "networking_settings",
    "oauth_keys",
  ]

  issuer  = "https://token.actions.githubusercontent.com"
  subject = local.terraform_accounts_subject
  custom_claim_rules = {
    repository_id       = data.github_repository.source.repo_id
    repository_owner_id = data.github_user.owner.id
  }
}
