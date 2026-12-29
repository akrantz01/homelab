variable "aws_account_role_arn" {
  type        = string
  description = "The ARN of OrganizationAccountAccessRole in the project's AWS account"
}

variable "state_bucket" {
  type = object({
    name   = string
    arn    = string
    region = string
  })
  description = "The bucket holding Terraform state"
}

variable "state_encryption_key_arn" {
  type        = string
  description = "The ARN of the KMS key encrypting Terraform state"
}
