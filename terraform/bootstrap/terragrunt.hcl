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
  state_bucket           = include.root.locals.config.state.bucket
  state_encryption_key   = include.root.locals.config.state.encryption_key
  cloudflare_account_id  = include.root.locals.config.cloudflare.account_id
  github_owner           = include.root.locals.config.github.owner
  gcp_organization_id    = include.root.locals.config.gcp.organization_id
  gcp_customer_id        = include.root.locals.config.gcp.customer_id
  gcp_billing_account    = include.root.locals.config.gcp.billing_account
  gcp_management_project = include.root.locals.config.gcp.management_project
}
