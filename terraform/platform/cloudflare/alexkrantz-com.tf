resource "cloudflare_ruleset" "alexkrantz_com_redirects" {
  zone_id = cloudflare_zone.zone["alexkrantz.com"].id
  name    = "default"
  kind    = "zone"
  phase   = "http_request_dynamic_redirect"

  rules = [
    {
      description = "Redirect alexkrantz.com to krantz.dev"
      expression  = "http.host in {\"alexkrantz.com\" \"www.alexkrantz.com\"}"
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

locals {
  alexkrantz_com_records = {
    "google-verification-1" = {
      type    = "TXT"
      name    = "alexkrantz.com"
      content = "google-site-verification=SOqaYmNDljyrZwu5srlS5CXmjEO1gy8Aw4pCJ1CrKfw"
    }
    "google-verification-2" = {
      type    = "TXT"
      name    = "alexkrantz.com"
      content = "google-site-verification=rnpdUKasZXihyc-mtIh-I_zxmuBhcP0TKUqmuPSUu4k"
    }
    "keybase-verification" = {
      type    = "TXT"
      name    = "alexkrantz.com"
      content = "keybase-site-verification=QKjccs1fyBCaH9I9hBhfcFSWkxognivrrKQU5eHH15o"
    }
    "placeholder-apex" = {
      type    = "AAAA"
      name    = "alexkrantz.com"
      content = "100::"
      proxied = true
    }
    "placeholder-www" = {
      type    = "AAAA"
      name    = "www.alexkrantz.com"
      content = "100::"
      proxied = true
    }
  }
}

resource "cloudflare_dns_record" "alexkrantz_com" {
  for_each = local.alexkrantz_com_records

  zone_id = cloudflare_zone.zone["alexkrantz.com"].id
  type    = each.value.type
  name    = each.value.name
  content = each.value.type == "TXT" ? "\"${each.value.content}\"" : each.value.content
  proxied = try(each.value.proxied, false)
  comment = try(each.value.comment, null)
  ttl     = 1
}

module "alexkrantz_com_email" {
  source  = "../../modules/zone-email"
  zone_id = cloudflare_zone.zone["alexkrantz.com"].id

  fastmail = true
  proton = {
    verification = "b12add40719b55b60d464a5395d378f09ad3221c"
    dkim_host    = "dcqc5zgxswhntw6eseugjlrluhntk7rfxgpgrzvv3hpi4a2d7yikq"
  }
  dmarc = "v=DMARC1; p=quarantine;"
}
