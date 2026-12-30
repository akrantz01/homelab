import {
  to = google_project.management
  id = var.gcp_management_project
}

import {
  to = google_org_policy_policy.allowed_policy_member_domains
  id = "organizations/${var.gcp_organization_id}/policies/iam.allowedPolicyMemberDomains"
}

locals {
  management_services = toset([
    "cloudbilling.googleapis.com",
    "cloudresourcemanager.googleapis.com",
    "iam.googleapis.com",
    "iamcredentials.googleapis.com",
    "orgpolicy.googleapis.com",
    "serviceusage.googleapis.com",
    "sts.googleapis.com",
  ])
}

resource "google_project" "management" {
  project_id      = var.gcp_management_project
  name            = "Management"
  org_id          = var.gcp_organization_id
  billing_account = var.gcp_billing_account

  auto_create_network = false
  deletion_policy     = "PREVENT"
}

resource "google_project_service" "management" {
  for_each = local.management_services

  project = google_project.management.project_id
  service = each.value

  disable_on_destroy = false
}

resource "google_org_policy_policy" "allowed_policy_member_domains" {
  name   = "organizations/${var.gcp_organization_id}/policies/iam.allowedPolicyMemberDomains"
  parent = "organizations/${var.gcp_organization_id}"

  spec {
    rules {
      values {
        allowed_values = [var.gcp_customer_id]
      }
    }
  }
}
