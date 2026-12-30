variable "aws_organization_root_id" {
  type        = string
  description = "The ID of the AWS organization's root"
}

variable "aws_plan_role_arn" {
  type        = string
  description = "The ARN of the plan environment's role in the identity account"
}
