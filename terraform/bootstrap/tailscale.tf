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
