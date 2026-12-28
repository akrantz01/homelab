import {
  to = github_branch_protection.main
  id = "${data.github_repository.source.name}:main"
}

resource "github_branch_protection" "main" {
  repository_id = data.github_repository.source.node_id
  pattern       = "main"

  enforce_admins                  = false
  require_signed_commits          = true
  required_linear_history         = true
  require_conversation_resolution = false
  allows_deletions                = false
  allows_force_pushes             = false
  lock_branch                     = false

  required_status_checks {
    strict = false
    contexts = [
      "GitGuardian Security Checks",
      "YAML",
      "Plan",
      "Lint",
      "Require Owner Approval",
    ]
  }
}
