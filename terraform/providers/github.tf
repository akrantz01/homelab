provider "github" {
  owner = var.github_owner
}

# tflint-ignore: terraform_standard_module_structure
variable "github_owner" {
  type        = string
  description = "The owner of the GitHub repository"
}
