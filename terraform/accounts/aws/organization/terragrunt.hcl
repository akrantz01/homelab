include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

include "provider_aws" {
  path = find_in_parent_folders("providers/aws.hcl")
}

inputs = {
  aws_organization_id       = include.root.locals.config.aws.organization_id
  aws_management_account_id = include.root.locals.config.aws.management_account_id
  state_bucket              = include.root.locals.config.state.bucket
  state_encryption_key      = include.root.locals.config.state.encryption_key
}
