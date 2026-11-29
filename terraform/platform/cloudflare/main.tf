terraform {
  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "5.29.0"
    }
  }
}

locals {
  hsts_disabled = {
    strict_transport_security = {
      enabled            = false
      include_subdomains = false
      max_age            = 0
      nosniff            = false
      preload            = false
    }
  }

  zones = {
    "alexkrantz.com" = {
      dnssec                   = true
      certificate_transparency = false
      settings = {
        "0rtt"          = "off"
        always_online   = "off"
        challenge_ttl   = 900
        early_hints     = "off"
        rocket_loader   = "on"
        tls_1_2_only    = "on"
        tls_1_3         = "on"
        tls_client_auth = "on"
      }
    }
    "krantz.cloud" = {
      dnssec                   = false
      certificate_transparency = false
      settings = {
        "0rtt"             = "off"
        always_online      = "off"
        early_hints        = "off"
        hotlink_protection = "off"
        min_tls_version    = "1.0"
        security_header    = local.hsts_disabled
        tls_1_3            = "on"
      }
    }
    "krantz.codes" = {
      dnssec                   = true
      certificate_transparency = true
      settings = {
        hotlink_protection = "off"
      }
    }
    "krantz.dev" = {
      dnssec                   = true
      certificate_transparency = true
      settings = {
        always_online     = "off"
        browser_cache_ttl = 86400
        early_hints       = "off"
        rocket_loader     = "on"
      }
    }
    "krantz.social" = {
      dnssec                   = true
      certificate_transparency = true
      settings = {
        hotlink_protection = "off"
        security_header    = local.hsts_disabled
      }
    }
    "krantz.to" = {
      dnssec                   = false
      certificate_transparency = false
      settings = {
        always_online      = "off"
        hotlink_protection = "off"
        min_tls_version    = "1.0"
        rocket_loader      = "on"
        security_header    = local.hsts_disabled
      }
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
  overrides = each.value.settings
  certificate_transparency = {
    enabled = each.value.certificate_transparency
    emails  = ["alex@krantz.dev"]
  }
}
