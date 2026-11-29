resource "cloudflare_ruleset" "krantz_codes_redirects" {
  zone_id = cloudflare_zone.zone["krantz.codes"].id
  name    = "default"
  kind    = "zone"
  phase   = "http_request_dynamic_redirect"

  rules = [
    {
      description = "Redirect from WWW to root"
      expression  = "(http.request.full_uri wildcard r\"https://www.*\")"
      action      = "redirect"
      action_parameters = {
        from_value = {
          status_code           = 301
          preserve_query_string = false
          target_url = {
            expression = "wildcard_replace(http.request.full_uri, r\"https://www.*\", r\"https://$${1}\")"
          }
        }
      }
    },
  ]
}
