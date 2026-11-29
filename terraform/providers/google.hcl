locals {
  secrets = yamldecode(sops_decrypt_file("${get_repo_root()}/secrets/github/terraform.yaml"))
}

generate "provider_google" {
  path      = "provider_google.tf"
  if_exists = "overwrite_terragrunt"
  contents  = file("${get_repo_root()}/terraform/providers/google.tf")
}

inputs = {
  gcp_project = local.secrets.gcp.project
  gcp_region  = local.secrets.regions.gcp
  gcp_default_labels = {
    managed-by = "terraform"
    repository = "alex_homelab"
    unit       = replace(trimprefix(get_terragrunt_dir(), "${get_repo_root()}/terraform/"), "/", "_")
  }
}
