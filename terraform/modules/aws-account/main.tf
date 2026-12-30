terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
    time = {
      source  = "hashicorp/time"
      version = "0.14.2"
    }
  }
}

resource "aws_organizations_account" "this" {
  name      = var.name
  email     = "admin+aws.${var.email_tag}@krantz.dev"
  parent_id = var.parent_id

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [email]
  }
}

resource "time_sleep" "this" {
  create_duration = "60s"

  triggers = {
    account_id = aws_organizations_account.this.id
  }
}
