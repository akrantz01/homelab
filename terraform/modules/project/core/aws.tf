locals {
  prefix = coalesce(var.prefix, var.repository)
}

resource "aws_iam_role" "project" {
  name        = local.name
  path        = "/projects/"
  description = "Deploys resources from the ${data.github_repository.project.full_name} repository on GitHub"

  assume_role_policy   = data.aws_iam_policy_document.trust.json
  permissions_boundary = var.boundary_policy_arn

  tags = {
    Project       = var.repository
    ProjectPrefix = local.prefix
  }
}

data "aws_iam_policy_document" "trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [var.github_oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = local.subjects
    }
  }
}

resource "aws_iam_role_policy_attachment" "state" {
  role       = aws_iam_role.project.name
  policy_arn = var.state_policy_arn
}
