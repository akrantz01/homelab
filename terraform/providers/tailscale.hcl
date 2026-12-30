locals {
  config = read_terragrunt_config("${get_repo_root()}/terraform/config.hcl").locals
}

generate "provider_tailscale" {
  path      = "provider_tailscale.tf"
  if_exists = "overwrite_terragrunt"
  contents  = file("${get_repo_root()}/terraform/providers/tailscale.tf")
}

inputs = {
  tailscale_tailnet = local.config.tailscale.tailnet
}
