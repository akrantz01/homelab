terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}

import {
  to = aws_organizations_account.management
  id = var.aws_management_account_id
}

resource "aws_organizations_account" "management" {
  name      = "Management"
  email     = "admin@krantz.dev"
  parent_id = var.aws_organization_root_id

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [email]
  }
}

resource "aws_iam_role" "plan_access" {
  name        = "PlanAccessRole"
  description = "Read-only access for the plan environment's role in the identity account"

  assume_role_policy = data.aws_iam_policy_document.plan_access_trust.json
}

resource "aws_iam_role_policy_attachments_exclusive" "plan_access" {
  role_name   = aws_iam_role.plan_access.name
  policy_arns = [data.aws_iam_policy.read_only_access.arn]
}

data "aws_iam_policy_document" "plan_access_trust" {
  statement {
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = [var.aws_plan_role_arn]
    }

    actions = ["sts:AssumeRole"]
  }
}

data "aws_iam_policy" "read_only_access" {
  name = "ReadOnlyAccess"
}
