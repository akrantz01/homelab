include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

include "provider_cloudflare" {
  path = find_in_parent_folders("providers/cloudflare.hcl")
}

inputs = {
  account_id = include.root.locals.secrets.cloudflare.account_id
}
