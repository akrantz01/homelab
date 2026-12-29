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
      "arn:aws:iam::*:role/GitHubActionsAccessRole",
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
