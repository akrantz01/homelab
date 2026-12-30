output "account_role_arns" {
  value = {
    tailfed = module.tailfed.role_arn
  }
  description = "The ARN of OrganizationAccountAccessRole in each project's account, keyed by repository"
}
