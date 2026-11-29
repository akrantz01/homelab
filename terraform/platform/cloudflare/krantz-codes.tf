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
