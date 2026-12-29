resource "google_project" "identity" {
  project_id      = "seismic-trail-519206-s9"
  name            = "Identity"
  org_id          = var.gcp_organization_id
  billing_account = var.gcp_billing_account

  auto_create_network = false
  deletion_policy     = "PREVENT"
}

resource "google_project_service" "identity" {
  for_each = toset([
    "cloudresourcemanager.googleapis.com",
    "iam.googleapis.com",
    "iamcredentials.googleapis.com",
    "sts.googleapis.com",
  ])

  project = google_project.identity.project_id
  service = each.value

  disable_on_destroy = false
}
