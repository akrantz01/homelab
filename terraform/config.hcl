locals {
  aws = {
    organization_id       = "o-kuf8ywax8j"
    management_account_id = "416515258441"
    state_account_id      = "393915987252"
    account_email         = "admin+aws.%s@krantz.dev"
    region                = "ca-central-1"
  }

  gcp = {
    organization_id    = "163646119693"
    customer_id        = "C01ps1449"
    billing_account    = "01A012-B02932-E14AE1"
    management_project = "magnetic-runway-517806-h2"
    region             = "us-central1"
  }

  cloudflare = {
    account_id = "bfa855c54ea8067ac8533b3822f63c2d"
  }

  github = {
    owner = "akrantz01"
  }

  tailscale = {
    tailnet = "TQv6A9wrS921CNTRL"
  }

  state = {
    bucket         = "tfstate-akrantz01-homelab"
    encryption_key = "arn:aws:kms:${local.aws.region}:${local.aws.state_account_id}:alias/terraform-state"
  }
}
