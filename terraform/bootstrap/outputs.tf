output "github_oidc_provider_arn" {
  value       = aws_iam_openid_connect_provider.github.arn
  description = "The ARN of the GitHub Actions OIDC identity provider"
}

output "state_bucket" {
  value = {
    name        = aws_s3_bucket.state.bucket
    arn         = aws_s3_bucket.state.arn
    region      = aws_s3_bucket.state.region
    kms_key_arn = data.aws_kms_alias.s3.target_key_arn
  }
  description = "The bucket holding Terraform state"
}

output "state_encryption_key" {
  value = {
    arn   = aws_kms_key.state.arn
    alias = aws_kms_alias.state.name
  }
  description = "The KMS key encrypting Terraform state and plans"
}

output "project_state_policy_arn" {
  value       = aws_iam_policy.project_state.arn
  description = "The ARN of the policy granting projects access to their Terraform state"
}

output "github_workload_identity_pool" {
  value = {
    id   = google_iam_workload_identity_pool.github.workload_identity_pool_id
    name = google_iam_workload_identity_pool.github.name
  }
  description = "The GCP workload identity pool for GitHub Actions"
}

output "project_boundary_policy_arn" {
  value       = aws_iam_policy.project_boundary.arn
  description = "The ARN of the permissions boundary for project roles"
}
