terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.74.0"
    }
    github = {
      source  = "integrations/github"
      version = "6.13.0"
    }
  }
}

data "github_repository" "project" {
  name = var.repository
}

locals {
  name      = "Project${replace(title(replace(var.repository, "/[_-]/", " ")), " ", "")}"
  state_key = "projects/${var.repository}/target/terraform.tfstate"
  subjects = concat(
    [for ref in var.refs : "repo:${data.github_repository.project.full_name}:ref:${ref}"],
    [for environment in var.environments : "repo:${data.github_repository.project.full_name}:environment:${environment}"],
  )
}
