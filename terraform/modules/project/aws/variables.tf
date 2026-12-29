variable "project" {
  type = object({
    role_name         = string
    state_policy_name = string
  })
  description = "The project to grant AWS access to, i.e. the project core module"
}

variable "policies" {
  type        = map(string)
  default     = {}
  description = "Inline policies (name => JSON document) granting the project's AWS permissions"
}

variable "policy_arns" {
  type        = list(string)
  default     = []
  description = "Managed policies to attach to the project's role"
}
