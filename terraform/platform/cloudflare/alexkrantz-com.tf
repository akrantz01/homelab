resource "cloudflare_ruleset" "alexkrantz_com_redirects" {
  zone_id = cloudflare_zone.zone["alexkrantz.com"].id
  name    = "default"
  kind    = "zone"
  phase   = "http_request_dynamic_redirect"

  rules = [
    {
      description = "Redirect www.alexkrantz.com to krantz.dev"
      expression  = "http.host eq \"www.alexkrantz.com\""
      action      = "redirect"
      action_parameters = {
        from_value = {
          status_code = 301
          target_url = {
            value = "https://krantz.dev"
          }
        }
      }
    },
  ]
}
