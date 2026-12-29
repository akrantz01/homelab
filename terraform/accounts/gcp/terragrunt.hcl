include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

include "provider_github" {
  path = find_in_parent_folders("providers/github.hcl")
}

include "provider_google" {
  path = find_in_parent_folders("providers/google.hcl")
}

terraform {
  extra_arguments "credentials" {
    commands = get_terraform_commands_that_need_vars()
    env_vars = {
      GOOGLE_BILLING_PROJECT = include.root.locals.config.gcp.management_project
      USER_PROJECT_OVERRIDE  = "true"
    }
  }
}

inputs = {
  gcp_organization_id = include.root.locals.config.gcp.organization_id
  gcp_billing_account = include.root.locals.config.gcp.billing_account
}
