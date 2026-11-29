resource "cloudflare_ruleset" "krantz_dev_redirects" {
  zone_id = cloudflare_zone.zone["krantz.dev"].id
  name    = "default"
  kind    = "zone"
  phase   = "http_request_dynamic_redirect"

  rules = [
    {
      description = "Redirect to resumes.krantz.dev to resume.krantz.dev"
      expression  = "(http.request.full_uri wildcard r\"https://resumes.krantz.dev/*\")"
      action      = "redirect"
      action_parameters = {
        from_value = {
          status_code           = 302
          preserve_query_string = false
          target_url = {
            expression = "wildcard_replace(http.request.full_uri, r\"https://resumes.krantz.dev/*\", r\"https://resume.krantz.dev/$${1}\")"
          }
        }
      }
    },
    {
      description = "Redirect www.krantz.dev to krantz.dev"
      expression  = "(http.request.full_uri wildcard r\"https://www.krantz.dev/*\")"
      action      = "redirect"
      action_parameters = {
        from_value = {
          status_code           = 301
          preserve_query_string = false
          target_url = {
            expression = "wildcard_replace(http.request.full_uri, r\"https://www.krantz.dev/*\", r\"https://krantz.dev/$${1}\")"
          }
        }
      }
    },
  ]
}

resource "cloudflare_ruleset" "krantz_dev_late_transform" {
  zone_id = cloudflare_zone.zone["krantz.dev"].id
  name    = "default"
  kind    = "zone"
  phase   = "http_request_late_transform"

  rules = [
    {
      description = "Remove X-Forwarded-* Headers"
      expression  = "any(http.request.headers.names[*] contains \"x-forwarded\")"
      action      = "rewrite"
      action_parameters = {
        headers = {
          X-Forwarded-For    = { operation = "remove" }
          X-Forwarded-Host   = { operation = "remove" }
          X-Forwarded-Method = { operation = "remove" }
          X-Forwarded-Uri    = { operation = "remove" }
        }
      }
    },
  ]
}

resource "cloudflare_ruleset" "krantz_dev_config" {
  zone_id = cloudflare_zone.zone["krantz.dev"].id
  name    = "default"
  kind    = "zone"
  phase   = "http_config_settings"

  rules = [
    {
      description = "Disable email obfuscation"
      expression  = "(http.host in {\"login.krantz.dev\" \"rss.krantz.dev\"})"
      action      = "set_config"
      action_parameters = {
        email_obfuscation = false
      }
    },
  ]
}

resource "cloudflare_ruleset" "krantz_dev_firewall" {
  zone_id = cloudflare_zone.zone["krantz.dev"].id
  name    = "default"
  kind    = "zone"
  phase   = "http_request_firewall_custom"

  rules = [
    {
      description = "Misbehaving IPs"
      expression  = "(ip.src eq 185.177.72.56)"
      action      = "block"
    },
    {
      description = "SvelteKit on Workers"
      expression  = "(http.host eq \"krantz.dev\") and (http.request.uri.path wildcard r\"*/wp-*\" or ends_with(http.request.uri.path, \".php\") or ends_with(http.request.uri.path, \"/wlwmanifest.xml\") or http.request.method eq \"HEAD\")"
      action      = "block"
    },
  ]
}
