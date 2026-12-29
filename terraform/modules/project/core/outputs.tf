output "repository" {
  value       = var.repository
  description = "The name of the project's GitHub repository"
}

output "repository_full_name" {
  value       = data.github_repository.project.full_name
  description = "The full name (owner/name) of the project's GitHub repository"
}

output "name" {
  value       = local.name
  description = "The name of the project's cloud identities"
}

output "oidc_subjects" {
  value       = local.subjects
  description = "The GitHub OIDC subjects allowed to act as the project"
}

output "role_name" {
  value       = aws_iam_role.project.name
  description = "The name of the role the project assumes"
}

output "role_arn" {
  value       = aws_iam_role.project.arn
  description = "The ARN of the role the project assumes"
}

output "state_policy_name" {
  value       = aws_iam_role_policy.state.name
  description = "The name of the inline policy granting the project access to its Terraform state"
}

output "state_key" {
  value       = local.state_key
  description = "The key of the project's Terraform state in the state bucket"
}
