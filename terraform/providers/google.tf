provider "google" {
  project = var.gcp_project
  region  = var.gcp_region

  default_labels = var.gcp_default_labels
}

# tflint-ignore: terraform_standard_module_structure
variable "gcp_project" {
  type        = string
  description = "The default project for the Google provider"
  default     = null
}

# tflint-ignore: terraform_standard_module_structure
variable "gcp_region" {
  type        = string
  description = "The region to deploy to for the Google provider"
}

# tflint-ignore: terraform_standard_module_structure
variable "gcp_default_labels" {
  type        = map(string)
  description = "The labels applied to every resource created by the Google provider"
}
