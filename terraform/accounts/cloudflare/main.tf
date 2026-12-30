terraform {
  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "5.30.0"
    }
    github = {
      source  = "integrations/github"
      version = "6.13.0"
    }
  }
}

locals {
  account_resources = jsonencode({
    "com.cloudflare.api.account.${var.cloudflare_account_id}" = "*"
  })

  zone_resources = jsonencode({
    "com.cloudflare.api.account.${var.cloudflare_account_id}" = {
      "com.cloudflare.api.account.zone.*" = "*"
    }
  })

  zone_permissions = [
    "Config Settings",
    "DNS",
    "Dynamic URL Redirects",
    "SSL and Certificates",
    "Zone Settings",
    "Zone Transform Rules",
    "Zone WAF",
    "Zone",
  ]
}

data "cloudflare_account_api_token_permission_groups_list" "write" {
  for_each = toset(local.zone_permissions)

  account_id = var.cloudflare_account_id
  name       = "${each.key} Write"
  scope      = "com.cloudflare.api.account.zone"
}

data "cloudflare_account_api_token_permission_groups_list" "read" {
  for_each = toset(local.zone_permissions)

  account_id = var.cloudflare_account_id
  name       = "${each.key} Read"
  scope      = "com.cloudflare.api.account.zone"
}

data "cloudflare_account_api_token_permission_groups_list" "account" {
  account_id = var.cloudflare_account_id
  scope      = "com.cloudflare.api.account"
}

data "cloudflare_account_api_token_permission_groups_list" "zone" {
  account_id = var.cloudflare_account_id
  scope      = "com.cloudflare.api.account.zone"
}

data "github_repository" "source" {
  name = "homelab"
}

resource "cloudflare_account_token" "platform" {
  account_id = var.cloudflare_account_id
  name       = "${data.github_repository.source.full_name} - Terraform ${title(var.github_environments.platform)} Environment"

  policies = [{
    effect    = "allow"
    resources = local.zone_resources
    permission_groups = concat(
      [for name in local.zone_permissions : { id = one(data.cloudflare_account_api_token_permission_groups_list.write[name].result).id }],
      [for name in local.zone_permissions : { id = one(data.cloudflare_account_api_token_permission_groups_list.read[name].result).id }],
    )
  }]
}

resource "cloudflare_account_token" "plan" {
  account_id = var.cloudflare_account_id
  name       = "${data.github_repository.source.full_name} - Terraform ${title(var.github_environments.plan)} Environment"

  policies = [
    {
      effect            = "allow"
      resources         = local.account_resources
      permission_groups = [for group in data.cloudflare_account_api_token_permission_groups_list.account.result : { id = group.id } if endswith(group.name, " Read")]
    },
    {
      effect            = "allow"
      resources         = local.zone_resources
      permission_groups = [for group in data.cloudflare_account_api_token_permission_groups_list.zone.result : { id = group.id } if endswith(group.name, " Read")]
    },
  ]
}

resource "github_actions_environment_secret" "platform" {
  repository = data.github_repository.source.name

  environment = var.github_environments.platform
  secret_name = "CLOUDFLARE_API_TOKEN"
  value       = cloudflare_account_token.platform.value
}

resource "github_actions_environment_secret" "plan" {
  repository = data.github_repository.source.name

  environment = var.github_environments.plan
  secret_name = "CLOUDFLARE_API_TOKEN"
  value       = cloudflare_account_token.plan.value
}
