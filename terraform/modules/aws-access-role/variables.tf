variable "environment" {
  type        = string
  description = "The GitHub environment whose role in the identity account assumes this role"
}

variable "trusted_role_arn" {
  type        = string
  description = "The ARN of the environment's role in the identity account"
}

variable "policy_arns" {
  type        = list(string)
  description = "The ARNs of policies attached in addition to ReadOnlyAccess"
  default     = []
}
