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
    time = {
      source  = "hashicorp/time"
      version = "0.14.2"
    }
  }
}

provider "aws" {
  alias  = "state"
  region = var.aws_region

  assume_role {
    role_arn = "arn:aws:iam::${time_sleep.state.triggers["account_id"]}:role/OrganizationAccountAccessRole"
  }

  default_tags {
    tags = var.aws_default_tags
  }
}

data "aws_caller_identity" "current" {}
