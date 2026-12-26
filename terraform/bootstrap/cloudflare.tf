locals {
  cloudflare_zone_permission_groups = { for group in data.cloudflare_account_api_token_permission_groups_list.zone.result : group.name => group.id }

  cloudflare_permissions = ["Config Settings", "DNS", "Dynamic URL Redirects", "SSL and Certificates", "Zone", "Zone Settings", "Zone Transform Rules", "Zone WAF"]

  cloudflare_zones = jsonencode({
    "com.cloudflare.api.account.${var.cloudflare_account_id}" = {
      "com.cloudflare.api.account.zone.*" = "*"
    }
  })
}

data "cloudflare_account_api_token_permission_groups_list" "zone" {
  account_id = var.cloudflare_account_id
  scope      = "com.cloudflare.api.account.zone"
}

resource "cloudflare_account_token" "plan" {
  account_id = var.cloudflare_account_id
  name       = "GitHub Actions - akrantz01/homelab - plan"

  policies = [
    {
      effect            = "allow"
      permission_groups = [for permission in local.cloudflare_permissions : { id = local.cloudflare_zone_permission_groups["${permission} Read"] }]
      resources         = local.cloudflare_zones
    },
  ]
}

resource "cloudflare_account_token" "apply" {
  account_id = var.cloudflare_account_id
  name       = "GitHub Actions - akrantz01/homelab - apply"

  policies = [
    {
      effect            = "allow"
      permission_groups = [for permission in local.cloudflare_permissions : { id = local.cloudflare_zone_permission_groups["${permission} Write"] }]
      resources         = local.cloudflare_zones
    },
  ]
}
