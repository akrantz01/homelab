variable "aws_organization_id" {
  type        = string
  description = "The ID of the AWS organization"
}

variable "aws_management_account_id" {
  type        = string
  description = "The ID of the AWS organization's management account"
}

variable "aws_state_account_id" {
  type        = string
  description = "The ID of the AWS account holding Terraform state"
}

variable "aws_account_email" {
  type        = string
  description = "The email address of new AWS accounts, with %s standing for the account's name"
}

variable "state_bucket" {
  type        = string
  description = "The name of the S3 bucket holding the Terraform state"
}

variable "state_encryption_key" {
  type        = string
  description = "The ARN of the KMS key encrypting Terraform state"
}
