include "root" {
  path = find_in_parent_folders("root.hcl")
}

include "provider_github" {
  path = find_in_parent_folders("providers/github.hcl")
}

include "provider_tailscale" {
  path = find_in_parent_folders("providers/tailscale.hcl")
}

dependency "github" {
  config_path = "../github"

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
  github_environments = dependency.github.outputs.environments
}
