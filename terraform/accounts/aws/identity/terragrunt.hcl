include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

include "provider_aws" {
  path = find_in_parent_folders("providers/aws.hcl")
}

include "provider_github" {
  path = find_in_parent_folders("providers/github.hcl")
}

dependency "organization" {
  config_path = "../organization"

  mock_outputs = {
    root_id = "r-mock"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
  mock_outputs_merge_strategy_with_state  = "shallow"
}

dependency "github" {
  config_path = "../../github"

  mock_outputs = {
    environments = {
      accounts     = "accounts"
      platform     = "platform"
      applications = "applications"
      plan         = "plan"
    }
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
  mock_outputs_merge_strategy_with_state  = "shallow"
}

inputs = {
  aws_organization_id      = include.root.locals.config.aws.organization_id
  aws_organization_root_id = dependency.organization.outputs.root_id
  aws_account_email        = include.root.locals.config.aws.account_email
  state_bucket             = include.root.locals.config.state.bucket
  state_encryption_key     = include.root.locals.config.state.encryption_key
  github_environments      = dependency.github.outputs.environments
}
