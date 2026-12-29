output "github_oidc_provider_arn" {
  value       = data.aws_iam_openid_connect_provider.github.arn
  description = "The ARN of the GitHub Actions OIDC identity provider"
}

output "state_bucket" {
  value = {
    name   = data.aws_s3_bucket.state.bucket
    region = data.aws_s3_bucket.state.region
  }
  description = "The bucket holding Terraform state"
}

output "project_state_policy_arn" {
  value       = aws_iam_policy.project_state.arn
  description = "The ARN of the policy granting projects access to their Terraform state"
}

output "project_boundary_policy_arn" {
  value       = aws_iam_policy.project_boundary.arn
  description = "The ARN of the permissions boundary for project roles"
}

output "state_bucket_arn" {
  value       = data.aws_s3_bucket.state.arn
  description = "The ARN of the bucket holding Terraform state"
}

output "state_encryption_key_arn" {
  value       = data.aws_kms_key.state.arn
  description = "The ARN of the key encrypting Terraform state"
}

output "project_account_role_arns" {
  value = {
    tailfed = module.tailfed_role.arn
  }
  description = "The ARN of OrganizationAccountAccessRole in each project's account, keyed by repository"
}
