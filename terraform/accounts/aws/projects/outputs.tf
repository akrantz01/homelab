output "organization_account_access_role_arns" {
  value = {
    tailfed = module.tailfed.organization_account_access_role_arn
  }
  description = "The ARN of OrganizationAccountAccessRole in each project's account, keyed by repository"
}

output "account_ids" {
  value = {
    tailfed = module.tailfed.id
  }
  description = "The ID of each project's account, keyed by repository"
}
