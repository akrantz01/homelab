terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}

import {
  to = aws_organizations_organization.organization
  id = var.aws_organization_id
}

resource "aws_organizations_organization" "organization" {
  feature_set          = "ALL"
  enabled_policy_types = ["RESOURCE_CONTROL_POLICY", "SERVICE_CONTROL_POLICY"]

  aws_service_access_principals = [
    "account.amazonaws.com",
    "iam.amazonaws.com",
    "sso.amazonaws.com",
  ]

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [feature_set]
  }
}

locals {
  root_id = aws_organizations_organization.organization.roots[0].id
}
