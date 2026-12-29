import {
  to = github_repository_environment.accounts
  id = "${data.github_repository.source.name}:accounts"
}

resource "github_repository_environment" "accounts" {
  repository  = data.github_repository.source.name
  environment = "accounts"

  can_admins_bypass = false

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "accounts" {
  repository     = data.github_repository.source.name
  environment    = github_repository_environment.accounts.environment
  branch_pattern = "main"
}

resource "github_repository_environment" "platform" {
  repository  = data.github_repository.source.name
  environment = "platform"

  can_admins_bypass = false

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "platform" {
  repository     = data.github_repository.source.name
  environment    = github_repository_environment.platform.environment
  branch_pattern = "main"
}

resource "github_repository_environment" "applications" {
  repository  = data.github_repository.source.name
  environment = "applications"

  can_admins_bypass = false

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

resource "github_repository_environment_deployment_policy" "applications" {
  repository     = data.github_repository.source.name
  environment    = github_repository_environment.applications.environment
  branch_pattern = "main"
}

import {
  to = github_repository_environment.plan
  id = "${data.github_repository.source.name}:plan"
}

resource "github_repository_environment" "plan" {
  repository  = data.github_repository.source.name
  environment = "plan"
}
