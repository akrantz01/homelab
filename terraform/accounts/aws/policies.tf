resource "aws_organizations_policy" "state_protection" {
  name        = "TerraformStateProtection"
  description = "Keeps the Terraform state bucket and key inside the organization and prevents deleting or disabling them"
  type        = "RESOURCE_CONTROL_POLICY"

  content = data.aws_iam_policy_document.state_protection.json
}

data "aws_iam_policy_document" "state_protection" {
  statement {
    sid       = "ProtectStateKey"
    effect    = "Deny"
    actions   = ["kms:DisableKey", "kms:ScheduleKeyDeletion"]
    resources = [data.aws_kms_key.state.arn]

    principals {
      type        = "*"
      identifiers = ["*"]
    }
  }

  statement {
    sid       = "ProtectStateBucket"
    effect    = "Deny"
    actions   = ["s3:DeleteBucket"]
    resources = [data.aws_s3_bucket.state.arn]

    principals {
      type        = "*"
      identifiers = ["*"]
    }
  }

  statement {
    sid       = "OrganizationPerimeter"
    effect    = "Deny"
    actions   = ["kms:*", "s3:*"]
    resources = ["*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "StringNotEqualsIfExists"
      variable = "aws:PrincipalOrgID"
      values   = [var.aws_organization_id]
    }

    condition {
      test     = "BoolIfExists"
      variable = "aws:PrincipalIsAWSService"
      values   = ["false"]
    }
  }

  statement {
    sid       = "EnforcedTLS"
    effect    = "Deny"
    actions   = ["s3:*"]
    resources = ["*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "BoolIfExists"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }

    condition {
      test     = "BoolIfExists"
      variable = "aws:PrincipalIsAWSService"
      values   = ["false"]
    }
  }
}

resource "aws_organizations_policy_attachment" "state_protection" {
  policy_id = aws_organizations_policy.state_protection.id
  target_id = aws_organizations_account.state.id
}

resource "aws_organizations_policy" "project_guardrails" {
  name        = "ProjectGuardrails"
  description = "Keeps project accounts from changing their own access or leaving the organization"
  type        = "SERVICE_CONTROL_POLICY"

  content = data.aws_iam_policy_document.project_guardrails.json
}

data "aws_iam_policy_document" "project_guardrails" {
  statement {
    sid    = "ProtectProjectAccess"
    effect = "Deny"
    actions = [
      "iam:Add*",
      "iam:Attach*",
      "iam:Create*",
      "iam:Delete*",
      "iam:Detach*",
      "iam:Put*",
      "iam:Remove*",
      "iam:Tag*",
      "iam:Untag*",
      "iam:Update*",
    ]
    resources = [
      "arn:aws:iam::*:role/projects/*",
      "arn:aws:iam::*:role/OrganizationAccountAccessRole",
      "arn:aws:iam::*:oidc-provider/*",
    ]

    condition {
      test     = "ArnNotLike"
      variable = "aws:PrincipalArn"
      values   = ["arn:aws:iam::*:role/OrganizationAccountAccessRole"]
    }
  }

  statement {
    sid       = "StayInOrganization"
    effect    = "Deny"
    actions   = ["organizations:LeaveOrganization"]
    resources = ["*"]
  }
}

resource "aws_organizations_policy_attachment" "project_guardrails" {
  policy_id = aws_organizations_policy.project_guardrails.id
  target_id = aws_organizations_organizational_unit.projects.id
}
