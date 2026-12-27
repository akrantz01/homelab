output "github_oidc_provider_arn" {
  value       = aws_iam_openid_connect_provider.github.arn
  description = "The ARN of the GitHub Actions OIDC identity provider"
}

output "state_bucket" {
  value = {
    name        = aws_s3_bucket.legacy_state.bucket
    arn         = aws_s3_bucket.legacy_state.arn
    region      = aws_s3_bucket.legacy_state.region
    kms_key_arn = data.aws_kms_alias.s3.target_key_arn
  }
  description = "The bucket holding Terraform state"
}

output "state_encryption_key" {
  value = {
    arn   = aws_kms_key.legacy_state.arn
    alias = aws_kms_alias.legacy_state.arn
  }
  description = "The KMS key encrypting Terraform state and plans"
}

output "project_state_policy_arn" {
  value       = aws_iam_policy.project_state.arn
  description = "The ARN of the policy granting projects access to their Terraform state"
}

output "project_boundary_policy_arn" {
  value       = aws_iam_policy.project_boundary.arn
  description = "The ARN of the permissions boundary for project roles"
}
