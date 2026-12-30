resource "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"

  client_id_list = ["sts.amazonaws.com"]
}

resource "aws_iam_role" "accounts" {
  name        = "HomelabEnvironmentAccounts"
  description = "The role assumed by the accounts environment in the akrantz01/homelab GitHub repository"

  assume_role_policy = data.aws_iam_policy_document.accounts_trust_policy.json
}

resource "aws_iam_role_policy_attachments_exclusive" "accounts" {
  role_name = aws_iam_role.accounts.name

  policy_arns = [data.aws_iam_policy.administrator_access.arn]
}

data "aws_iam_policy" "administrator_access" {
  name = "AdministratorAccess"
}

data "aws_iam_policy_document" "accounts_trust_policy" {
  statement {
    effect = "Allow"

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    actions = ["sts:AssumeRoleWithWebIdentity"]

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = [local.terraform_accounts_subject]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:repository_id"
      values   = [data.github_repository.source.repo_id]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:repository_owner_id"
      values   = [data.github_user.owner.id]
    }
  }
}
