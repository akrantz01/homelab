locals {
  config = read_terragrunt_config("${get_repo_root()}/terraform/config.hcl").locals
}

generate "provider_google" {
  path      = "provider_google.tf"
  if_exists = "overwrite_terragrunt"
  contents  = file("${get_repo_root()}/terraform/providers/google.tf")
}

inputs = {
  gcp_project = local.config.gcp.project
  gcp_region  = local.config.gcp.region
  gcp_default_labels = {
    managed-by = "terraform"
    repository = "alex_homelab"
    unit       = replace(trimprefix(get_terragrunt_dir(), "${get_repo_root()}/terraform/"), "/", "_")
  }
}
