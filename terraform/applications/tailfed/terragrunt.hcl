include "root" {
  path = find_in_parent_folders("root.hcl")
}

include "provider_aws" {
  path = find_in_parent_folders("providers/aws.hcl")
}

include "provider_google" {
  path = find_in_parent_folders("providers/google.hcl")
}

include "provider_tailscale" {
  path = find_in_parent_folders("providers/tailscale.hcl")
}

dependency "tailscale" {
  config_path = "../../platform/tailscale"

  mock_outputs = {
    tags = {
      tailfed = "tag:tailfed"
    }
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
  mock_outputs_merge_strategy_with_state  = "shallow"
}

inputs = {
  tailscale_tag = dependency.tailscale.outputs.tags.tailfed
}
