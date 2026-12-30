include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

include "provider_aws" {
  path = find_in_parent_folders("providers/aws.hcl")
}

dependency "organization" {
  config_path = "../organization"

  mock_outputs = {
    root_id = "r-mock"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
  mock_outputs_merge_strategy_with_state  = "shallow"
}

dependency "identity" {
  config_path = "../identity"

  mock_outputs = {
    plan_role_arn = "arn:aws:iam::000000000000:role/HomelabEnvironmentPlan"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
  mock_outputs_merge_strategy_with_state  = "shallow"
}

inputs = {
  aws_management_account_id = include.root.locals.config.aws.management_account_id
  aws_organization_root_id  = dependency.organization.outputs.root_id
  aws_plan_role_arn         = dependency.identity.outputs.plan_role_arn
}
