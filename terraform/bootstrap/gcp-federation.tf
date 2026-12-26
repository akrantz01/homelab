locals {
  accounts_organization_roles = toset([
    "roles/iam.organizationRoleAdmin",
    "roles/orgpolicy.policyAdmin",
    "roles/resourcemanager.folderAdmin",
    "roles/resourcemanager.organizationAdmin",
    "roles/resourcemanager.projectCreator",
  ])
}

resource "google_iam_workload_identity_pool" "github" {
  project                   = google_project.management.project_id
  workload_identity_pool_id = "github"
  display_name              = "GitHub Actions"
  description               = "Provides federated access to GitHub"

  depends_on = [google_project_service.management]
}

resource "google_iam_workload_identity_pool_provider" "homelab" {
  project                            = google_project.management.project_id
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

resource "google_service_account" "accounts" {
  project      = google_project.management.project_id
  account_id   = "homelab-environment-accounts"
  display_name = "HomelabEnvironmentAccounts"
  description  = "The service account impersonated by the accounts environment in the akrantz01/homelab GitHub repository"
}

resource "google_service_account_iam_binding" "accounts_workload_identity" {
  service_account_id = google_service_account.accounts.name
  role               = "roles/iam.workloadIdentityUser"
  members            = ["principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/attribute.environment/${github_repository_environment.accounts.environment}"]
}

resource "google_organization_iam_member" "accounts" {
  for_each = local.accounts_organization_roles

  org_id = var.gcp_organization_id
  role   = each.value
  member = google_service_account.accounts.member
}

resource "google_billing_account_iam_member" "accounts" {
  billing_account_id = var.gcp_billing_account
  role               = "roles/billing.admin"
  member             = google_service_account.accounts.member
}
