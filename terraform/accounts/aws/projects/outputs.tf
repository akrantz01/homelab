output "account_role_arns" {
  value = {
    tailfed = module.tailfed_role.arn
  }
  description = "The ARN of OrganizationAccountAccessRole in each project's account, keyed by repository"
}
