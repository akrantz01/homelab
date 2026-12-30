output "id" {
  value       = time_sleep.this.triggers["account_id"]
  description = "The ID of the member account"
}

output "organization_account_access_role_arn" {
  value       = "arn:aws:iam::${time_sleep.this.triggers["account_id"]}:role/OrganizationAccountAccessRole"
  description = "The ARN of the member account's OrganizationAccountAccessRole"
}
