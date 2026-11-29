locals {
  krantz_to_records = {
    "placeholder-apex" = {
      type    = "AAAA"
      name    = "krantz.to"
      content = "100::"
      proxied = true
    }
    "placeholder-manage" = {
      type    = "AAAA"
      name    = "manage.krantz.to"
      content = "100::"
      proxied = true
    }
  }
}

resource "cloudflare_dns_record" "krantz_to" {
  for_each = local.krantz_to_records

  zone_id = cloudflare_zone.zone["krantz.to"].id
  type    = each.value.type
  name    = each.value.name
  content = each.value.type == "TXT" ? "\"${each.value.content}\"" : each.value.content
  proxied = try(each.value.proxied, false)
  comment = try(each.value.comment, null)
  ttl     = 1
}

module "krantz_to_email" {
  source  = "../../modules/zone-email"
  zone_id = cloudflare_zone.zone["krantz.to"].id

  fastmail = true
  simplelogin = {
    verification = "mfbcdzoagtpbgsododkwrrrgxtgqma"
  }
  dmarc = "v=DMARC1; p=quarantine; pct=100; adkim=s; aspf=s"
}
