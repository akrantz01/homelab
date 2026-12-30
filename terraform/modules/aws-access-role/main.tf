terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}

resource "aws_iam_role" "this" {
  name        = "${title(var.environment)}AccessRole"
  description = "Access for the ${var.environment} environment's role in the identity account"

  assume_role_policy = data.aws_iam_policy_document.trust.json
}

resource "aws_iam_role_policy_attachments_exclusive" "this" {
  role_name   = aws_iam_role.this.name
  policy_arns = concat([data.aws_iam_policy.read_only_access.arn], var.policy_arns)
}

data "aws_iam_policy_document" "trust" {
  statement {
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = [var.trusted_role_arn]
    }

    actions = ["sts:AssumeRole"]
  }
}

data "aws_iam_policy" "read_only_access" {
  name = "ReadOnlyAccess"
}
