variable "repository" {
  type        = string
  description = "The name of the project's GitHub repository"
}

variable "refs" {
  type        = list(string)
  default     = []
  description = "The git refs allowed to assume the project's role (e.g. refs/heads/main, refs/tags/*)"

  validation {
    condition     = alltrue([for ref in var.refs : !strcontains(trimsuffix(ref, "*"), "*") && !strcontains(ref, "?")])
    error_message = "Refs may only use * as a trailing wildcard, and no ?, so they match the same way in every cloud."
  }
}

variable "environments" {
  type        = list(string)
  default     = []
  description = "The GitHub environments allowed to assume the project's role"

  validation {
    condition     = length(var.refs) + length(var.environments) > 0
    error_message = "At least one of refs or environments must be set."
  }

  validation {
    condition     = alltrue([for environment in var.environments : !strcontains(trimsuffix(environment, "*"), "*") && !strcontains(environment, "?")])
    error_message = "Environments may only use * as a trailing wildcard, and no ?, so they match the same way in every cloud."
  }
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
