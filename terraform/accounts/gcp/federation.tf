data "github_repository" "source" {
  name = "homelab"
}

data "github_user" "owner" {
  username = var.github_owner
}

resource "google_iam_workload_identity_pool" "github" {
  project                   = google_project.identity.project_id
  workload_identity_pool_id = "github"
  display_name              = "GitHub Actions"
  description               = "Provides federated access to GitHub"

  depends_on = [google_project_service.identity]
}

resource "google_iam_workload_identity_pool_provider" "homelab" {
  project                            = google_project.identity.project_id
  workload_identity_pool_id          = google_iam_workload_identity_pool.github.workload_identity_pool_id
  workload_identity_pool_provider_id = replace(data.github_repository.source.full_name, "/", "-")
  display_name                       = data.github_repository.source.full_name

  attribute_condition = "assertion.repository_id == \"${data.github_repository.source.repo_id}\" && assertion.repository_owner_id == \"${data.github_user.owner.id}\""
  attribute_mapping = {
    "google.subject"        = "assertion.sub"
    "attribute.environment" = "assertion.environment"
  }

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }
}
