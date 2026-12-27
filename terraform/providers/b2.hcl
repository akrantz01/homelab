generate "provider_b2" {
  path      = "provider_b2.tf"
  if_exists = "overwrite_terragrunt"
  contents  = file("${get_repo_root()}/terraform/providers/b2.tf")
}
