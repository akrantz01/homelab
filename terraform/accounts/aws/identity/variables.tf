variable "aws_organization_id" {
  type        = string
  description = "The ID of the AWS organization"
}

variable "aws_organization_root_id" {
  type        = string
  description = "The ID of the AWS organization's root"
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

variable "github_environments" {
  type        = map(string)
  description = "The names of the GitHub environments each tier and plan sign in through"
}
