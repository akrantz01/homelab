terraform {
  required_providers {
    github = {
      source  = "integrations/github"
      version = "6.13.0"
    }
    google = {
      source  = "hashicorp/google"
      version = "8.12.0"
    }
  }
}

data "google_project" "current" {}

resource "google_iam_workload_identity_pool_provider" "project" {
  workload_identity_pool_id          = var.workload_identity_pool.id
  workload_identity_pool_provider_id = replace(var.project.repository_full_name, "/", "-")
  display_name                       = var.project.repository_full_name

  attribute_condition = "assertion.repository == \"${var.project.repository_full_name}\" && (${join(" || ", [
    for subject in var.project.oidc_subjects :
    endswith(subject, "*") ? "assertion.sub.startsWith(\"${trimsuffix(subject, "*")}\")" : "assertion.sub == \"${subject}\""
  ])})"
  attribute_mapping = {
    "google.subject"       = "assertion.sub"
    "attribute.repository" = "assertion.repository"
  }

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }
}

resource "google_service_account" "project" {
  account_id   = "project-${var.project.repository}"
  display_name = var.project.name
  description  = "Deploys resources from the ${var.project.repository_full_name} repository on GitHub"
}

resource "google_service_account_iam_member" "project_workload_identity" {
  service_account_id = google_service_account.project.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${var.workload_identity_pool.name}/attribute.repository/${var.project.repository_full_name}"
}

resource "google_project_iam_member" "project" {
  for_each = var.roles

  project = data.google_project.current.project_id
  role    = each.key
  member  = google_service_account.project.member

  dynamic "condition" {
    for_each = each.value != null ? [each.value] : []

    content {
      title      = var.project.name
      expression = condition.value
    }
  }
}

resource "google_project_service" "project" {
  for_each = toset(var.services)

  service = each.value

  disable_on_destroy = false
}

resource "github_actions_variable" "gcp_project" {
  repository    = var.project.repository
  variable_name = "GCP_PROJECT"
  value         = data.google_project.current.project_id
}

resource "github_actions_variable" "gcp_workload_identity_provider" {
  repository    = var.project.repository
  variable_name = "GCP_WORKLOAD_IDENTITY_PROVIDER"
  value         = google_iam_workload_identity_pool_provider.project.name
}

resource "github_actions_variable" "gcp_service_account" {
  repository    = var.project.repository
  variable_name = "GCP_SERVICE_ACCOUNT"
  value         = google_service_account.project.email
}
