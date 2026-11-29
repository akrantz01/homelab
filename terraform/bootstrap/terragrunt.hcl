include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

include "provider_aws" {
  path = find_in_parent_folders("providers/aws.hcl")
}

include "provider_cloudflare" {
  path = find_in_parent_folders("providers/cloudflare.hcl")
}

include "provider_google" {
  path = find_in_parent_folders("providers/google.hcl")
}

include "provider_tailscale" {
  path = find_in_parent_folders("providers/tailscale.hcl")
}

exclude {
  if      = true
  actions = ["all_except_output"]
}

inputs = {
  state_bucket          = include.root.locals.secrets.state.bucket
  state_encryption_key  = include.root.locals.secrets.state.encryption_key
  cloudflare_account_id = include.root.locals.secrets.cloudflare.account_id
}
