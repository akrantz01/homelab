terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}

provider "aws" {
  alias  = "identity"
  region = var.aws_region

  assume_role {
    role_arn = "arn:aws:iam::${aws_organizations_account.identity.id}:role/OrganizationAccountAccessRole"
  }

  default_tags {
    tags = var.aws_default_tags
  }
}
