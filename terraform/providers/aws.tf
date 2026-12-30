provider "aws" {
  region = var.aws_region

  dynamic "assume_role" {
    for_each = var.aws_assume_role_account_id == null ? [] : [var.aws_assume_role_account_id]

    content {
      role_arn = "arn:aws:iam::${assume_role.value}:role/${var.aws_assume_role_name}"
    }
  }

  default_tags {
    tags = var.aws_default_tags
  }
}

# tflint-ignore: terraform_standard_module_structure
variable "aws_region" {
  type        = string
  description = "The region to deploy to for the AWS provider"
}

# tflint-ignore: terraform_standard_module_structure
variable "aws_default_tags" {
  type        = map(string)
  description = "The tags applied to every resource created by the AWS provider"
}

# tflint-ignore: terraform_standard_module_structure
variable "aws_assume_role_account_id" {
  type        = string
  description = "The account whose role the default AWS provider assumes, or null to stay in the signed-in account"
  default     = null
}

# tflint-ignore: terraform_standard_module_structure
variable "aws_assume_role_name" {
  type        = string
  description = "The name of the role the AWS provider assumes in each account"
  default     = null
}
