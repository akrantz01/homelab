variable "state_bucket" {
  type        = string
  description = "The name of the S3 bucket holding the Terraform state"
}

variable "state_encryption_key" {
  type        = string
  description = "The name of the KMS key used to encrypt Terraform state"
}

variable "cloudflare_account_id" {
  type        = string
  description = "The ID of the Cloudflare account"
}
