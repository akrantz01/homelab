include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

include "provider_aws" {
  path = find_in_parent_folders("providers/aws.hcl")
}

include "provider_cloudflare" {
  path = find_in_parent_folders("providers/cloudflare.hcl")
}

include "provider_google" {
  path = find_in_parent_folders("providers/google.hcl")
}

include "provider_tailscale" {
  path = find_in_parent_folders("providers/tailscale.hcl")
}

exclude {
  if      = true
  actions = ["all_except_output"]
}

locals {
  secrets = yamldecode(sops_decrypt_file("${get_repo_root()}/secrets/bootstrap.yaml"))
}

terraform {
  extra_arguments "credentials" {
    commands = get_terraform_commands_that_need_vars()
    env_vars = {
      B2_APPLICATION_KEY_ID         = local.secrets.b2.application_key_id
      B2_APPLICATION_KEY            = local.secrets.b2.application_key
      CLOUDFLARE_API_TOKEN          = local.secrets.cloudflare.bootstrap
      GITHUB_TOKEN                  = local.secrets.github.token
      TAILSCALE_OAUTH_CLIENT_ID     = local.secrets.tailscale.client_id
      TAILSCALE_OAUTH_CLIENT_SECRET = local.secrets.tailscale.client_secret
      GOOGLE_BILLING_PROJECT        = include.root.locals.config.gcp.management_project
      USER_PROJECT_OVERRIDE         = "true"
    }
  }
}

inputs = {
  state_bucket           = include.root.locals.config.state.bucket
  state_encryption_key   = include.root.locals.config.state.encryption_key
  aws_organization_id    = include.root.locals.config.aws.organization_id
  aws_account_email      = include.root.locals.config.aws.account_email
  cloudflare_account_id  = include.root.locals.config.cloudflare.account_id
  github_owner           = include.root.locals.config.github.owner
  gcp_organization_id    = include.root.locals.config.gcp.organization_id
  gcp_customer_id        = include.root.locals.config.gcp.customer_id
  gcp_billing_account    = include.root.locals.config.gcp.billing_account
  gcp_management_project = include.root.locals.config.gcp.management_project

  forwarded_action_variables = {
    accounts = {
      APP_ID = local.secrets.github.apps.accounts.id
      APP_INSTALLATION_ID = local.secrets.github.apps.accounts.installation_id
    }
    plan = {
      APP_ID = local.secrets.github.apps.plan.id
      APP_INSTALLATION_ID = local.secrets.github.apps.plan.installation_id
    }
  }
  forwarded_action_secrets   = {
    accounts = {
      APP_PRIVATE_KEY = local.secrets.github.apps.accounts.private_key
      CLOUDFLARE_API_TOKEN = local.secrets.cloudflare.accounts
    }
    plan = {
      APP_PRIVATE_KEY = local.secrets.github.apps.plan.private_key
    }
  }
}
