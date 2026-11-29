terraform {
  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "5.29.0"
    }
  }
}

locals {
  zones = {
    "alexkrantz.com" = {
      dnssec = true
    }
    "krantz.cloud" = {
      dnssec = false
    }
    "krantz.codes" = {
      dnssec = true
    }
    "krantz.dev" = {
      dnssec = true
    }
    "krantz.social" = {
      dnssec = true
    }
    "krantz.to" = {
      dnssec = false
    }
  }
}

resource "cloudflare_zone" "zone" {
  for_each = local.zones

  account = {
    id = var.account_id
  }
  name = each.key
  type = "full"
}

resource "cloudflare_zone_dnssec" "zone" {
  for_each = local.zones

  zone_id = cloudflare_zone.zone[each.key].id
  status  = each.value.dnssec ? "active" : "disabled"
}

module "settings" {
  source   = "../../modules/zone-settings"
  for_each = local.zones

  zone_id   = cloudflare_zone.zone[each.key].id
  overrides = try(each.value.overrides, {})
  certificate_transparency = {
    enabled = true
    emails  = ["alex@krantz.dev"]
  }
}
