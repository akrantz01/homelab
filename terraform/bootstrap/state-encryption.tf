resource "aws_kms_key" "state" {
  provider = aws.state

  description = "OpenTofu state and plan encryption"

  key_usage                = "ENCRYPT_DECRYPT"
  customer_master_key_spec = "SYMMETRIC_DEFAULT"
  enable_key_rotation      = true
  deletion_window_in_days  = 30

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_kms_alias" "state" {
  provider = aws.state

  name          = "alias/terraform-state"
  target_key_id = aws_kms_key.state.key_id

  lifecycle {
    postcondition {
      condition     = self.arn == var.state_encryption_key
      error_message = "State encryption key must be updated in config.hcl"
    }
  }
}

resource "aws_kms_key_policy" "state" {
  provider = aws.state

  key_id = aws_kms_key.state.key_id
  policy = data.aws_iam_policy_document.state_key_policy.json

  lifecycle {
    ignore_changes = [policy]
  }
}

data "aws_iam_policy_document" "state_key_policy" {
  statement {
    sid    = "AccountAccess"
    effect = "Allow"

    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::${aws_organizations_account.state.id}:root",
        "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root",
      ]
    }

    actions   = ["kms:*"]
    resources = ["*"]
  }
}

resource "aws_kms_key" "legacy_state" {
  description = "OpenTofu state and plan encryption"

  key_usage                = "ENCRYPT_DECRYPT"
  customer_master_key_spec = "SYMMETRIC_DEFAULT"
  enable_key_rotation      = true
  deletion_window_in_days  = 30

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_kms_alias" "legacy_state" {
  name          = "alias/terraform-state"
  target_key_id = aws_kms_key.legacy_state.key_id
}

resource "aws_kms_key_policy" "legacy_state" {
  key_id = aws_kms_key.legacy_state.key_id
  policy = data.aws_iam_policy_document.legacy_state_key_policy.json
}

data "aws_iam_policy_document" "legacy_state_key_policy" {
  statement {
    sid    = "RootUserPermissions"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }

    actions   = ["kms:*"]
    resources = ["*"]
  }

  statement {
    sid    = "GitHubActions"
    effect = "Allow"

    principals {
      type = "AWS"
      identifiers = [
        aws_iam_role.plan.arn,
        aws_iam_role.apply.arn,
      ]
    }

    actions   = ["kms:GenerateDataKey", "kms:Decrypt"]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "kms:EncryptionContext:repository"
      values   = [data.github_repository.source.full_name]
    }
  }
}
