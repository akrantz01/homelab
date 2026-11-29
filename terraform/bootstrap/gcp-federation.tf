resource "google_project_service" "federation" {
  for_each = toset([
    "cloudresourcemanager.googleapis.com",
    "iam.googleapis.com",
    "iamcredentials.googleapis.com",
    "serviceusage.googleapis.com",
    "sts.googleapis.com",
  ])

  service = each.value

  disable_on_destroy = false
}

resource "google_iam_workload_identity_pool" "github" {
  workload_identity_pool_id = "github"
  display_name              = "GitHub Actions"
  description               = "GitHub Actions workflows in homelab and its projects, one provider per repository"

  depends_on = [google_project_service.federation]
}

resource "google_iam_workload_identity_pool_provider" "homelab" {
  workload_identity_pool_id          = google_iam_workload_identity_pool.github.workload_identity_pool_id
  workload_identity_pool_provider_id = replace(data.github_repository.source.full_name, "/", "-")
  display_name                       = data.github_repository.source.full_name

  attribute_condition = "assertion.repository == \"${data.github_repository.source.full_name}\""
  attribute_mapping = {
    "google.subject"       = "assertion.sub"
    "attribute.repository" = "assertion.repository"
  }

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }
}

resource "google_service_account" "plan" {
  account_id   = "homelab-terraform-plan"
  display_name = "HomelabTerraformPlan"
  description  = "The service account impersonated by the Terraform Plan job in the akrantz01/homelab repository on GitHub"
}

resource "google_service_account_iam_member" "plan_workload_identity" {
  service_account_id = google_service_account.plan.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/attribute.repository/${data.github_repository.source.full_name}"
}

resource "google_project_iam_member" "plan" {
  for_each = toset([
    "roles/iam.securityReviewer",
    "roles/viewer",
  ])

  project = data.google_project.current.project_id
  role    = each.value
  member  = google_service_account.plan.member
}

resource "google_service_account" "apply" {
  account_id   = "homelab-terraform-apply"
  display_name = "HomelabTerraformApply"
  description  = "The service account impersonated by the Terraform Apply job in the akrantz01/homelab repository on GitHub"
}

resource "google_service_account_iam_member" "apply_workload_identity" {
  service_account_id = google_service_account.apply.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principal://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/subject/${local.terraform_apply_subject}"
}

resource "google_project_iam_member" "apply" {
  for_each = toset([
    "roles/compute.admin",
    "roles/iam.serviceAccountAdmin",
    "roles/iam.serviceAccountUser",
    "roles/iam.workloadIdentityPoolAdmin",
    "roles/resourcemanager.projectIamAdmin",
    "roles/serviceusage.serviceUsageAdmin",
  ])

  project = data.google_project.current.project_id
  role    = each.value
  member  = google_service_account.apply.member
}
