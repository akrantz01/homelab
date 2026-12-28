terraform {
  required_providers {
    github = {
      source  = "integrations/github"
      version = "6.13.0"
    }
  }
}

data "github_repository" "source" {
  name = "homelab"
}
