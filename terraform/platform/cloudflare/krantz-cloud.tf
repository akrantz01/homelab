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
