locals {
  config = read_terragrunt_config("${get_repo_root()}/terraform/config.hcl").locals
}

remote_state {
  backend = "s3"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
  config = {
    region = local.config.aws.region
    bucket = local.config.state.bucket
    key    = "${path_relative_to_include()}/terraform.tfstate"

    encrypt      = true
    use_lockfile = true
  }
  encryption = {
    key_provider       = "aws_kms"
    kms_key_id         = local.config.state.encryption_key
    key_spec           = "AES_256"
    region             = local.config.aws.region
    encryption_context = { repository = "akrantz01/homelab" }
    enforced           = true
  }
}

terraform {
  source = "${get_repo_root()}/terraform//${path_relative_to_include()}"

  extra_arguments "disable_input" {
    commands  = get_terraform_commands_that_need_input()
    arguments = ["-input=false"]
  }
}

terraform_binary = "tofu"
