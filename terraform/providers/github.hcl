locals {
  config = read_terragrunt_config("${get_repo_root()}/terraform/config.hcl").locals
}

generate "provider_github" {
  path      = "provider_github.tf"
  if_exists = "overwrite_terragrunt"
  contents  = file("${get_repo_root()}/terraform/providers/github.tf")
}

inputs = {
  github_owner = local.config.github.owner
}
