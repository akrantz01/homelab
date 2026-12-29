terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}

resource "aws_iam_role_policy" "project" {
  for_each = var.policies

  name   = each.key
  role   = var.project.role_name
  policy = each.value
}

resource "aws_iam_role_policies_exclusive" "project" {
  role_name    = var.project.role_name
  policy_names = concat([var.project.state_policy_name], [for policy in aws_iam_role_policy.project : policy.name])
}

resource "aws_iam_role_policy_attachments_exclusive" "project" {
  role_name   = var.project.role_name
  policy_arns = var.policy_arns
}
