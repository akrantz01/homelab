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
      expression  = "http.host eq \"www.krantz.dev\""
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

locals {
  krantz_dev_records = {
    "atlassian-verification" = {
      type    = "TXT"
      name    = "krantz.dev"
      content = "atlassian-domain-verification=McLjy//CayRJ8y/9rIhDIYkvNHl3UxcVxzW1kEtLLoSzGcM2snxyuk9yBoc0PCFf"
      comment = "Atlassian Domain Verification"
    }
    "atproto-alex" = {
      type    = "TXT"
      name    = "_atproto.alex.krantz.dev"
      content = "did=did:plc:zfg3l3jcgrldg6lieewwtgwp"
      comment = "Bluesky Handle verification"
    }
    "dkim-cf2024-1" = {
      type    = "TXT"
      name    = "cf2024-1._domainkey.krantz.dev"
      content = "v=DKIM1; h=sha256; k=rsa; p=MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAiweykoi+o48IOGuP7GR3X0MOExCUDY/BCRHoWBnh3rChl7WhdyCxW3jgq1daEjPPqoi7sJvdg5hEQVsgVRQP4DcnQDVjGMbASQtrY4WmB1VebF+RPJB2ECPsEDTpeiI5ZyUAwJaVX7r6bznU67g7LvFq35yIo4sdlmtZGV+i0H4cpYH9+3JJ78k\" \"m4KXwaf9xUJCWF6nxeD+qG6Fyruw1Qlbds2r85U9dkNDVAS3gioCvELryh1TxKGiVTkg4wqHTyHfWsp7KD3WQHYJn0RyfJJu6YEmL77zonn7p2SRMvTMP3ZEXibnC9gz3nnhR6wcYL8Q7zXypKTMD58bTixDSJwIDAQAB"
    }
    "dkim-dkim" = {
      type    = "TXT"
      name    = "dkim._domainkey.krantz.dev"
      content = "v=DKIM1;k=rsa;t=s;s=email;p=MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAvzmwrTBKWi4HTDbcXH9/MTlcgl/xe72eLgVg7z5GoPIhNBF+EVTCsMhGNohQXizSnkv2gpSePdBKMXq5Z7sneZrX0cbZLame+uD7xKQglfJvUqZH+mLwwJTeJHUXksQ3oWKRjKZrEa1wHTXh55AcUh03CEpBQo++66yYHT658muyu0xvfu/C5T+\" \"NQ0VdETTM6zqLzyXUNhF1OP54sIMsw2JkqyO56yzsCI0jQCkuBWTkNCovn+MZNG+e/gD04vkEK1b9MIOU3aOeUif3pgISapu5dsX4quwp8jKBXNbMblel7qm0XnVkcu62cA69mEBOfrFkIVhFvRvMaptplmOI7wIDAQAB"
    }
    "dkim-mailo-automated" = {
      type    = "TXT"
      name    = "mailo._domainkey.automated.krantz.dev"
      content = "k=rsa; p=MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAssgyG3FHulKBYwARqrqnHzmkYvM80CPQJxo8joGIztoGntxEh/nWm1q41jHPLmow6hE7RrUQUmX39gExx/nVSafnyqJN5klDwzTsFkFdpJeJ3OKvDthTxWaEDOosVKfKvRenM3zGfe+mMH6M3dl7obdxNMw3GCl5qPQmyOnVTpprVGY3RsGe8Rq2sX9Fun/2Q896jebnT8\" \"1Evgpz/JGPRuk70at1vOKpuyoCf/MxWHXE5uqEmcv71pHfkBMomPT5R5KxcTMhBa6zGVpqboLXS13zmTpsGhl8qCHGc2Z6w8O3IuyRoojtkMFkBIT7UmWXH4I1UcZtN0QBzaLuzQdIQwIDAQAB"
    }
    "google-verification-1" = {
      type    = "TXT"
      name    = "krantz.dev"
      content = "google-site-verification=Q1HGtXMmulCJORa6IbojgoFQ5xGIwrvzyYl8L4n0NA8"
    }
    "google-verification-2" = {
      type    = "TXT"
      name    = "krantz.dev"
      content = "google-site-verification=Z70nKeV8PEq-5rorOzHaZLzKpLPGWEagh7FeFz1hcaE"
    }
    "ms" = {
      type    = "TXT"
      name    = "krantz.dev"
      content = "MS=ms77890434"
    }
    "placeholder-apex" = {
      type    = "AAAA"
      name    = "krantz.dev"
      content = "100::"
      proxied = true
    }
    "placeholder-www" = {
      type    = "AAAA"
      name    = "www.krantz.dev"
      content = "100::"
      proxied = true
    }
  }
}

resource "cloudflare_dns_record" "krantz_dev" {
  for_each = local.krantz_dev_records

  zone_id = cloudflare_zone.zone["krantz.dev"].id
  type    = each.value.type
  name    = each.value.name
  content = each.value.type == "TXT" ? "\"${each.value.content}\"" : each.value.content
  proxied = try(each.value.proxied, false)
  comment = try(each.value.comment, null)
  ttl     = 1
}

module "krantz_dev_email" {
  source  = "../../modules/zone-email"
  zone_id = cloudflare_zone.zone["krantz.dev"].id

  fastmail = true
  proton = {
    verification = "df2866f33e5a1af403106257dd3081684bd67d76"
    dkim_host    = "dmbhx6cdghvbfrlnvurlm4qvnbyrpgubnkqvq2mxe65j4xq3vetnq"
  }
  postmark = {
    dkim = {
      selector = "20241020204944pm"
      key      = "k=rsa;p=MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQCC64yHCOc54NerjRVKVAxHKFtUXzw8UUuu+sjntPUv6fDwq5XISxhJ/hqmn+oiVUMoEcv47KQ2EwwDRA77dx7cNzdxpdEGt/iz/GVNvlDnj32w5677AyTtnKwt1I84uoyzeCXxYsoYpVgymCTTw56ISfscjCXnkVEehNEsZJ0BuQIDAQAB"
    }
  }
  dmarc = "v=DMARC1; p=quarantine; rua=mailto:6620ce1bbb0a4484b200cfd193c2291e@dmarc-reports.cloudflare.net;"
}
