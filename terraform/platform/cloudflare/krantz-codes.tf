resource "cloudflare_ruleset" "krantz_codes_redirects" {
  zone_id = cloudflare_zone.zone["krantz.codes"].id
  name    = "default"
  kind    = "zone"
  phase   = "http_request_dynamic_redirect"

  rules = [
    {
      description = "Redirect www.krantz.codes to krantz.codes"
      expression  = "http.host eq \"www.krantz.codes\""
      action      = "redirect"
      action_parameters = {
        from_value = {
          status_code           = 301
          preserve_query_string = true
          target_url = {
            expression = "concat(\"https://krantz.codes\", http.request.uri.path)"
          }
        }
      }
    },
  ]
}

locals {
  krantz_codes_records = {
    "placeholder-www" = {
      type    = "AAAA"
      name    = "www.krantz.codes"
      content = "100::"
      proxied = true
      comment = "Created during Cloudflare Rules deployment process for Redirect from WWW to root"
    }
  }
}

resource "cloudflare_dns_record" "krantz_codes" {
  for_each = local.krantz_codes_records

  zone_id = cloudflare_zone.zone["krantz.codes"].id
  type    = each.value.type
  name    = each.value.name
  content = each.value.type == "TXT" ? "\"${each.value.content}\"" : each.value.content
  proxied = try(each.value.proxied, false)
  comment = try(each.value.comment, null)
  ttl     = 1
}

module "krantz_codes_email" {
  source  = "../../modules/zone-email"
  zone_id = cloudflare_zone.zone["krantz.codes"].id

  postmark = {
    dkim = {
      selector = "20260429211953pm"
      key      = "v=DKIM1; k=rsa;p=MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQDxPRoNv0HOfp6AWG9l9djs2+kgs7G+Bebd9XDMI/CXfjN2ym4tliVo6qQYxRfccYKP79XXmjwIQzu/Lq+HOaGteBX/yET5BC4rt3DnW4pEkCf8jq4pQLAYWb5jFed3149Gjx7M3sdmUj+LlcIFHoIUWthxmLEm1M3Yj7B4jUqJEwIDAQAB"
    }
    previous_dkim = {
      selector = "20260429212755pm"
      key      = "v=DKIM1; k=rsa;p=MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQCBpIZn3+e8rTagoZVHgabSW/vjluJltE09uA18bKlj/CmO3nlRLsq5JRfm+B4+JM2F+XcDllVJwwAacms+A0d90Vp6ldgjbx7mscnEFy1ThesAEe/gVQpg8AL6+aBAJFKHwi6LXI2VRLeIDG/nivx81s8rYWu7tmZBupMBXxq1YwIDAQAB"
    }
  }
  dmarc = "v=DMARC1; p=reject; sp=reject; adkim=s; aspf=s; rua=mailto:bb8591ef8b744da7a3fe961791f14223@dmarc-reports.cloudflare.net;"
}
