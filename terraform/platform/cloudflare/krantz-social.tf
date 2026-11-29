module "krantz_social_email" {
  source  = "../../modules/zone-email"
  zone_id = cloudflare_zone.zone["krantz.social"].id

  postmark = {
    dkim = {
      selector = "20260131050034pm"
      key      = "k=rsa;p=MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQDYKwxhSEQzTg3lZahFam3Sc70dDGfEDUZGavU6gasv9FldRzGaLSE3ATICxw/bT7DUiFRCznoY4zjOi6l4GAktOnKDBxEyjNxGfzugEWKBzkF75pF9bdv47+ishwlaPt+EaQfVCCtp2yd0t/hk6qVa9epKIuf8153XBO1WnFq7BwIDAQAB"
    }
  }
  dmarc = "v=DMARC1; p=none; rua=mailto:0ef1bc7160114c25bc1ef1f83a27428e@dmarc-reports.cloudflare.net"
}
