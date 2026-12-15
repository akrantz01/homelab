locals {
  aws = {
    account_id = "416515258441"
    region     = "ca-central-1"
  }

  gcp = {
    project = "krantz-dev-default"
    region  = "us-central1"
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
    bucket         = "akrantz01-homelab-terraform"
    encryption_key = "arn:aws:kms:${local.aws.region}:${local.aws.account_id}:alias/terraform-state"
  }
}
