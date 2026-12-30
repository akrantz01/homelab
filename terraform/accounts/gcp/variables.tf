variable "gcp_organization_id" {
  type        = string
  description = "The ID of the GCP organization"
}

variable "gcp_billing_account" {
  type        = string
  description = "The ID of the billing account projects are linked to"
}

variable "gcp_management_project" {
  type        = string
  description = "The ID of the GCP management project"
}

variable "github_environments" {
  type        = map(string)
  description = "The names of the GitHub environments each tier and plan sign in through"
}
