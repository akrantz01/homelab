variable "state_bucket" {
  type        = string
  description = "The name of the S3 bucket holding the Terraform state"
}

variable "state_encryption_key" {
  type        = string
  description = "The name of the KMS key used to encrypt Terraform state"
}

variable "aws_organization_id" {
  type        = string
  description = "The ID of the AWS organization"
}

variable "aws_account_email" {
  type        = string
  description = "The email address of new AWS accounts, with %s standing for the account's name"
}

variable "cloudflare_account_id" {
  type        = string
  description = "The ID of the Cloudflare account"
}

variable "github_owner" {
  type        = string
  description = "The owner of the GitHub repository"
}

variable "gcp_organization_id" {
  type        = string
  description = "The numeric ID of the Google Cloud organization"
}

variable "gcp_customer_id" {
  type        = string
  description = "The Cloud Identity customer ID that owns the Google Cloud organization"
}

variable "gcp_management_project" {
  type        = string
  description = "The ID of the Google Cloud management project, which holds the accounts tier's sign-in"
}

variable "gcp_billing_account" {
  type        = string
  description = "The ID of the Google Cloud billing account"
}

variable "forwarded_action_secrets" {
  type        = map(map(string))
  description = "GitHub Actions secrets to forward to the repository and environment"
  sensitive   = true
}

variable "forwarded_action_variables" {
  type        = map(map(string))
  description = "GitHub Actions variables to forward to the repository and environment"
}
