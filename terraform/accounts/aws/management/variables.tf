variable "aws_management_account_id" {
  type        = string
  description = "The ID of the AWS organization's management account"
}

variable "aws_organization_root_id" {
  type        = string
  description = "The ID of the AWS organization's root"
}

variable "aws_plan_role_arn" {
  type        = string
  description = "The ARN of the role the plan environment signs in to"
}
