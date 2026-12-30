locals {
  config = read_terragrunt_config("${get_repo_root()}/terraform/config.hcl").locals

  unit = trimprefix(get_terragrunt_dir(), "${get_repo_root()}/terraform/")
  plan = get_terraform_command() == "plan"

  apply_role_names = {
    accounts     = "OrganizationAccountAccessRole"
    projects     = "OrganizationAccountAccessRole"
    platform     = "PlatformAccessRole"
    applications = "ApplicationsAccessRole"
  }
}

generate "provider_aws" {
  path      = "provider_aws.tf"
  if_exists = "overwrite_terragrunt"
  contents  = file("${get_repo_root()}/terraform/providers/aws.tf")
}

inputs = {
  aws_region = local.config.aws.region
  aws_default_tags = {
    ManagedBy  = "Terraform"
    Repository = "alex/homelab"
    Unit       = local.unit
  }

  aws_assume_role_name       = local.plan ? "PlanAccessRole" : lookup(local.apply_role_names, split("/", local.unit)[0], null)
  aws_assume_role_account_id = local.plan ? local.config.aws.management_account_id : null
}
