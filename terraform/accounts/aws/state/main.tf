terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}

import {
  to = aws_organizations_account.state
  id = var.aws_state_account_id
}

resource "aws_organizations_account" "state" {
  name      = "TerraformState"
  email     = format(var.aws_account_email, "terraform-state")
  parent_id = var.aws_organization_root_id

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [email]
  }
}

data "aws_s3_bucket" "state" {
  bucket = var.state_bucket
}

data "aws_kms_key" "state" {
  key_id = var.state_encryption_key
}
