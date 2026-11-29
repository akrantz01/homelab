variable "project" {
  type = object({
    repository           = string
    repository_full_name = string
    name                 = string
    oidc_subjects        = list(string)
  })
  description = "The project to grant GCP access to, i.e. the project core module"
}

variable "workload_identity_pool" {
  type = object({
    id   = string
    name = string
  })
  description = "The shared GCP workload identity pool for GitHub Actions"
}

variable "roles" {
  type        = map(string)
  default     = {}
  description = "Roles to grant the project in the provider's GCP project (role => IAM condition expression, or null for none)"
}

variable "services" {
  type        = list(string)
  default     = []
  description = "The APIs to enable in the provider's GCP project for the project"
}
