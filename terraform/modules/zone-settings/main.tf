terraform {
  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "5.29.0"
    }
  }
}

locals {
  defaults = {
    "0rtt"                   = "on"
    always_online            = "on"
    always_use_https         = "on"
    automatic_https_rewrites = "on"
    brotli                   = "on"
    browser_check            = "on"
    browser_cache_ttl        = 21600
    challenge_ttl            = 1800
    early_hints              = "on"
    email_obfuscation        = "on"
    hotlink_protection       = "on"
    http2                    = "on"
    http3                    = "on"
    ip_geolocation           = "on"
    ipv6                     = "on"
    min_tls_version          = "1.2"
    opportunistic_encryption = "on"
    origin_max_http_version  = "2"
    rocket_loader            = "off"
    security_header = {
      strict_transport_security = {
        enabled            = true
        include_subdomains = true
        max_age            = 15552000
        nosniff            = true
        preload            = true
      }
    }
    security_level  = "medium"
    ssl             = "strict"
    tls_1_2_only    = "off"
    tls_1_3         = "zrt"
    tls_client_auth = "off"
    websockets      = "on"
  }

  settings = merge(local.defaults, var.overrides)
}

resource "cloudflare_zone_setting" "setting" {
  for_each = local.settings

  zone_id    = var.zone_id
  setting_id = each.key
  value      = each.value
}

resource "cloudflare_ct_alerting" "alerting" {
  zone_id = var.zone_id
  enabled = var.certificate_transparency.enabled
  emails  = var.certificate_transparency.enabled ? var.certificate_transparency.emails : null
}
