terraform {
  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "5.29.0"
    }
  }
}

data "cloudflare_zone" "zone" {
  zone_id = var.zone_id
}

locals {
  domain = data.cloudflare_zone.zone.name

  spf_includes = compact([
    var.proton != null ? "include:_spf.protonmail.ch" : "",
    var.simplelogin != null ? "include:simplelogin.co" : "",
    var.fastmail ? "include:spf.messagingengine.com" : "",
  ])

  base = {
    spf   = { type = "TXT", name = local.domain, content = length(local.spf_includes) > 0 ? "v=spf1 ${join(" ", local.spf_includes)} ~all" : "v=spf1 -all" }
    dmarc = { type = "TXT", name = "_dmarc.${local.domain}", content = var.dmarc }
  }

  fastmail = var.fastmail ? merge(
    {
      mx-us1 = { type = "MX", name = local.domain, content = "us1-smtp.messagingengine.com", priority = 10 }
      mx-us2 = { type = "MX", name = local.domain, content = "us2-smtp.messagingengine.com", priority = 20 }
    },
    { for n in [1, 2, 3] : "dkim-fm${n}" => { type = "CNAME", name = "fm${n}._domainkey.${local.domain}", content = "fm${n}.${local.domain}.dkim.fmhosted.com" } },
  ) : {}

  proton = var.proton != null ? merge(
    { protonmail-verification = { type = "TXT", name = local.domain, content = "protonmail-verification=${var.proton.verification}" } },
    { for selector in ["protonmail", "protonmail2", "protonmail3"] : "dkim-${selector}" => { type = "CNAME", name = "${selector}._domainkey.${local.domain}", content = "${selector}.domainkey.${var.proton.dkim_host}.domains.proton.ch" } },
  ) : {}

  postmark = var.postmark != null ? merge(
    {
      postmark-bounces                     = { type = "CNAME", name = "bounces.${local.domain}", content = "pm.mtasv.net", comment = "Postmark Return-Path" }
      "dkim-${var.postmark.dkim.selector}" = { type = "TXT", name = "${var.postmark.dkim.selector}._domainkey.${local.domain}", content = var.postmark.dkim.key, comment = "Postmark DKIM" }
    },
    var.postmark.previous_dkim != null ? {
      "dkim-${var.postmark.previous_dkim.selector}" = { type = "TXT", name = "${var.postmark.previous_dkim.selector}._domainkey.${local.domain}", content = var.postmark.previous_dkim.key, comment = "Postmark DKIM (old)" }
    } : {},
  ) : {}

  simplelogin = var.simplelogin != null ? merge(
    { sl-verification = { type = "TXT", name = local.domain, content = "sl-verification=${var.simplelogin.verification}" } },
    { for selector in ["dkim", "dkim02", "dkim03"] : "dkim-${selector}" => { type = "CNAME", name = "${selector}._domainkey.${local.domain}", content = "${selector}._domainkey.simplelogin.co" } },
  ) : {}

  records = merge(local.base, local.fastmail, local.proton, local.postmark, local.simplelogin)
}

resource "cloudflare_dns_record" "record" {
  for_each = local.records

  zone_id  = var.zone_id
  type     = each.value.type
  name     = each.value.name
  content  = each.value.type == "TXT" ? "\"${join("\" \"", regexall(".{1,255}", each.value.content))}\"" : each.value.content
  priority = try(each.value.priority, null)
  comment  = try(each.value.comment, null)
  ttl      = 1
}
