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

resource "google_service_account" "plan" {
  project      = google_project.identity.project_id
  account_id   = "homelab-environment-plan"
  display_name = "HomelabEnvironmentPlan"
  description  = "The service account impersonated by the plan environment in the ${data.github_repository.source.full_name} GitHub repository"

  depends_on = [google_project_service.identity]
}

resource "google_service_account_iam_binding" "plan_workload_identity" {
  service_account_id = google_service_account.plan.name
  role               = "roles/iam.workloadIdentityUser"
  members            = ["principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/attribute.environment/${var.github_environments.plan}"]
}

resource "google_organization_iam_member" "plan" {
  for_each = toset([
    "roles/iam.securityReviewer",
    "roles/reader",
  ])

  org_id = var.gcp_organization_id
  role   = each.value
  member = google_service_account.plan.member
}

resource "google_billing_account_iam_member" "plan" {
  billing_account_id = var.gcp_billing_account
  role               = "roles/billing.viewer"
  member             = google_service_account.plan.member
}

resource "google_project_iam_member" "plan_service_usage" {
  project = var.gcp_management_project
  role    = "roles/serviceusage.serviceUsageConsumer"
  member  = google_service_account.plan.member
}

resource "github_actions_environment_variable" "plan_workload_identity_provider" {
  repository = data.github_repository.source.name

  environment   = var.github_environments.plan
  variable_name = "GCP_WORKLOAD_IDENTITY_PROVIDER"
  value         = google_iam_workload_identity_pool_provider.homelab.name
}

resource "github_actions_environment_variable" "tier_workload_identity_provider" {
  for_each = toset(["platform", "applications"])

  repository = data.github_repository.source.name

  environment   = var.github_environments[each.key]
  variable_name = "GCP_WORKLOAD_IDENTITY_PROVIDER"
  value         = google_iam_workload_identity_pool_provider.homelab.name
}

resource "github_actions_environment_variable" "plan_service_account" {
  repository = data.github_repository.source.name

  environment   = var.github_environments.plan
  variable_name = "GCP_SERVICE_ACCOUNT"
  value         = google_service_account.plan.email
}
