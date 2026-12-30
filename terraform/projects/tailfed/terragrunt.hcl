include "root" {
  path = find_in_parent_folders("root.hcl")
}

include "aws" {
  path = find_in_parent_folders("providers/aws.hcl")
}

include "github" {
  path = find_in_parent_folders("providers/github.hcl")
}

dependency "accounts_aws_projects" {
  config_path = "../../accounts/aws/projects"

  mock_outputs = {
    account_ids = {
      tailfed = "000000000000"
    }
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
  mock_outputs_merge_strategy_with_state  = "shallow"
}

dependency "accounts_aws_state" {
  config_path = "../../accounts/aws/state"

  mock_outputs = {
    state_bucket = {
      name   = "mock-state"
      arn    = "arn:aws:s3:::mock-state"
      region = "ca-central-1"
    }
    state_encryption_key_arn = "arn:aws:kms:ca-central-1:000000000000:key/00000000-0000-0000-0000-000000000000"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
  mock_outputs_merge_strategy_with_state  = "shallow"
}

inputs = {
  # The artifacts bucket lives in us-east-1, not the default region
  aws_region = "us-east-1"

  aws_assume_role_account_id = dependency.accounts_aws_projects.outputs.account_ids["tailfed"]
  state_bucket               = dependency.accounts_aws_state.outputs.state_bucket
  state_encryption_key_arn   = dependency.accounts_aws_state.outputs.state_encryption_key_arn
}
