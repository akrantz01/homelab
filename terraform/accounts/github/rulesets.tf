data "github_app" "actions" {
  slug = "github-actions"
}

data "github_app" "gitguardian" {
  slug = "gitguardian"
}

resource "github_repository_ruleset" "main" {
  repository  = data.github_repository.source.name
  name        = "main"
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["~DEFAULT_BRANCH"]
      exclude = []
    }
  }

  rules {
    deletion                = true
    non_fast_forward        = true
    required_linear_history = true
    required_signatures     = true

    required_status_checks {
      strict_required_status_checks_policy = false

      required_check {
        context        = "GitGuardian Security Checks"
        integration_id = data.github_app.gitguardian.id
      }

      required_check {
        context        = "YAML"
        integration_id = data.github_app.actions.id
      }

      required_check {
        context        = "Plan"
        integration_id = data.github_app.actions.id
      }

      required_check {
        context        = "Lint"
        integration_id = data.github_app.actions.id
      }

      required_check {
        context        = "Require Owner Approval"
        integration_id = data.github_app.actions.id
      }
    }
  }
}
