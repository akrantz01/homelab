locals {
  existing_zone_ids = {
    "alexkrantz.com" = "5b874ed62f9b1ecb67ac5ea6a08453a1"
    "krantz.cloud"   = "373eff0d07bc46bd7fa6540cd77d8cd9"
    "krantz.codes"   = "61b69c9d80c12b5715cbc0c3da148de0"
    "krantz.dev"     = "32069dd7b7058e3d8da6ef17f51fe280"
    "krantz.social"  = "d71d38c33590aa3317ad33b95a622cd9"
    "krantz.to"      = "8bd1c869bbbc0f0bcabb607c3b588aef"
  }

  default_setting_ids = [
    "0rtt", "always_online", "always_use_https", "automatic_https_rewrites", "brotli", "browser_check", "early_hints",
    "email_obfuscation", "hotlink_protection", "http2", "http3", "ip_geolocation", "ipv6", "min_tls_version",
    "opportunistic_encryption", "origin_max_http_version", "rocket_loader", "security_header", "security_level", "ssl",
    "tls_1_3", "websockets",
  ]

  existing_settings = merge([
    for zone, id in local.existing_zone_ids : {
      for setting in distinct(concat(local.default_setting_ids, keys(local.zones[zone].settings))) : "${zone}/${setting}" => { zone = zone, id = id, setting = setting }
    }
  ]...)
}

import {
  for_each = local.existing_zone_ids
  to       = cloudflare_zone.zone[each.key]
  id       = each.value
}

import {
  for_each = local.existing_zone_ids
  to       = cloudflare_zone_dnssec.zone[each.key]
  id       = each.value
}

import {
  for_each = local.existing_settings
  to       = module.settings[each.value.zone].cloudflare_zone_setting.setting[each.value.setting]
  id       = "${each.value.id}/${each.value.setting}"
}

import {
  for_each = local.existing_zone_ids
  to       = module.settings[each.key].cloudflare_ct_alerting.alerting
  id       = each.value
}
