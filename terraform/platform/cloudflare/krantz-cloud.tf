resource "cloudflare_ruleset" "krantz_cloud_redirects" {
  zone_id = cloudflare_zone.zone["krantz.cloud"].id
  name    = "default"
  kind    = "zone"
  phase   = "http_request_dynamic_redirect"

  rules = [
    {
      description = "Redirect krantz.cloud to krantz.dev"
      expression  = "http.host in {\"krantz.cloud\" \"www.krantz.cloud\"}"
      action      = "redirect"
      action_parameters = {
        from_value = {
          status_code           = 301
          preserve_query_string = true
          target_url = {
            expression = "concat(\"https://krantz.dev\", http.request.uri.path)"
          }
        }
      }
    },
  ]
}

resource "cloudflare_ruleset" "krantz_cloud_firewall" {
  zone_id = cloudflare_zone.zone["krantz.cloud"].id
  name    = "default"
  kind    = "zone"
  phase   = "http_request_firewall_custom"

  rules = [
    {
      description = "Misbehaving IPs"
      expression  = "(ip.src eq 185.177.72.56)"
      action      = "block"
    },
  ]
}

locals {
  krantz_cloud_records = {
    "google-site-verification" = {
      type    = "TXT"
      name    = "krantz.cloud"
      content = "google-site-verification=fvryWfDWjRjtfsFObBsMgv00HwQHzGv2S8T16HQAfF8"
      comment = "Google Cloud Identity Free domain verification"
    }
    "placeholder-apex" = {
      type    = "AAAA"
      name    = "krantz.cloud"
      content = "100::"
      proxied = true
    }
    "placeholder-www" = {
      type    = "AAAA"
      name    = "www.krantz.cloud"
      content = "100::"
      proxied = true
    }
  }
}

resource "cloudflare_dns_record" "krantz_cloud" {
  for_each = local.krantz_cloud_records

  zone_id = cloudflare_zone.zone["krantz.cloud"].id
  type    = each.value.type
  name    = each.value.name
  content = each.value.type == "TXT" ? "\"${each.value.content}\"" : each.value.content
  proxied = try(each.value.proxied, false)
  comment = try(each.value.comment, null)
  ttl     = 1
}

module "krantz_cloud_email" {
  source  = "../../modules/zone-email"
  zone_id = cloudflare_zone.zone["krantz.cloud"].id

  fastmail = true
  dmarc    = "v=DMARC1; p=reject; sp=reject; adkim=s; aspf=s;"
}
