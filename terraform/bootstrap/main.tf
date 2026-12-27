terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
    b2 = {
      source  = "Backblaze/b2"
      version = "0.15.0"
    }
    # tflint-ignore: terraform_unused_required_providers
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "5.30.0"
    }
    github = {
      source  = "integrations/github"
      version = "6.13.0"
    }
    google = {
      source  = "hashicorp/google"
      version = "8.12.0"
    }
    tailscale = {
      source  = "tailscale/tailscale"
      version = "0.30.0"
    }
  }
}

provider "aws" {
  alias  = "state"
  region = var.aws_region

  assume_role {
    role_arn = "arn:aws:iam::${aws_organizations_account.state.id}:role/OrganizationAccountAccessRole"
  }

  default_tags {
    tags = var.aws_default_tags
  }
}

provider "b2" {}

provider "github" {}

data "aws_caller_identity" "current" {}
