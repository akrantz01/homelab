variable "aws_organization_root_id" {
  type        = string
  description = "The ID of the AWS organization's root"
}

variable "aws_account_email" {
  type        = string
  description = "The email address of new AWS accounts, with %s standing for the account's name"
}
