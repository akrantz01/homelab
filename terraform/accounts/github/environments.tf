import {
  to = github_repository_environment.accounts
  id = "${data.github_repository.source.name}:accounts"
}

resource "github_repository_environment" "accounts" {
  repository  = data.github_repository.source.name
  environment = "accounts"

  can_admins_bypass = false

  deployment_branch_policy {
    protected_branches     = true
    custom_branch_policies = false
  }
}

import {
  to = github_repository_environment.plan
  id = "${data.github_repository.source.name}:plan"
}

resource "github_repository_environment" "plan" {
  repository  = data.github_repository.source.name
  environment = "plan"
}
