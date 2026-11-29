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
