output "arn" {
  value       = "arn:aws:iam::${time_sleep.this.triggers["account_id"]}:role/OrganizationAccountAccessRole"
  description = "The ARN of the account's OrganizationAccountAccessRole"
}
