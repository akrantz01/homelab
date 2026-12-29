output "root_id" {
  value       = local.root_id
  description = "The ID of the organization's root"
}

output "github_oidc_provider_arn" {
  value       = data.aws_iam_openid_connect_provider.github.arn
  description = "The ARN of the GitHub Actions OIDC identity provider"
}

output "project_state_policy_arn" {
  value       = aws_iam_policy.project_state.arn
  description = "The ARN of the policy granting projects access to their Terraform state"
}

output "project_boundary_policy_arn" {
  value       = aws_iam_policy.project_boundary.arn
  description = "The ARN of the permissions boundary for project roles"
}
