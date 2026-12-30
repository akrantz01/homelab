import {
  to = google_org_policy_policy.uniform_bucket_level_access
  id = "organizations/${var.gcp_organization_id}/policies/storage.uniformBucketLevelAccess"
}

resource "google_org_policy_policy" "uniform_bucket_level_access" {
  name   = "organizations/${var.gcp_organization_id}/policies/storage.uniformBucketLevelAccess"
  parent = "organizations/${var.gcp_organization_id}"

  spec {
    rules {
      enforce = "TRUE"
    }
  }
}

import {
  to = google_org_policy_policy.disable_service_account_key_creation
  id = "organizations/${var.gcp_organization_id}/policies/iam.managed.disableServiceAccountKeyCreation"
}

resource "google_org_policy_policy" "disable_service_account_key_creation" {
  name   = "organizations/${var.gcp_organization_id}/policies/iam.managed.disableServiceAccountKeyCreation"
  parent = "organizations/${var.gcp_organization_id}"

  spec {
    rules {
      enforce = "TRUE"
    }
  }
}

import {
  to = google_org_policy_policy.disable_service_account_key_upload
  id = "organizations/${var.gcp_organization_id}/policies/iam.disableServiceAccountKeyUpload"
}

resource "google_org_policy_policy" "disable_service_account_key_upload" {
  name   = "organizations/${var.gcp_organization_id}/policies/iam.disableServiceAccountKeyUpload"
  parent = "organizations/${var.gcp_organization_id}"

  spec {
    rules {
      enforce = "TRUE"
    }
  }
}

import {
  to = google_org_policy_policy.automatic_iam_grants_for_default_service_accounts
  id = "organizations/${var.gcp_organization_id}/policies/iam.automaticIamGrantsForDefaultServiceAccounts"
}

resource "google_org_policy_policy" "automatic_iam_grants_for_default_service_accounts" {
  name   = "organizations/${var.gcp_organization_id}/policies/iam.automaticIamGrantsForDefaultServiceAccounts"
  parent = "organizations/${var.gcp_organization_id}"

  spec {
    rules {
      enforce = "TRUE"
    }
  }
}

import {
  to = google_org_policy_policy.allowed_contact_domains
  id = "organizations/${var.gcp_organization_id}/policies/essentialcontacts.managed.allowedContactDomains"
}

resource "google_org_policy_policy" "allowed_contact_domains" {
  name   = "organizations/${var.gcp_organization_id}/policies/essentialcontacts.managed.allowedContactDomains"
  parent = "organizations/${var.gcp_organization_id}"

  spec {
    rules {
      enforce = "TRUE"
      parameters = jsonencode({
        allowedDomains = ["@krantz.cloud"]
      })
    }
  }
}

import {
  to = google_org_policy_policy.restrict_protocol_forwarding_creation_for_types
  id = "organizations/${var.gcp_organization_id}/policies/compute.managed.restrictProtocolForwardingCreationForTypes"
}

resource "google_org_policy_policy" "restrict_protocol_forwarding_creation_for_types" {
  name   = "organizations/${var.gcp_organization_id}/policies/compute.managed.restrictProtocolForwardingCreationForTypes"
  parent = "organizations/${var.gcp_organization_id}"

  spec {
    rules {
      enforce = "TRUE"
      parameters = jsonencode({
        allowedSchemes = ["INTERNAL"]
      })
    }
  }
}
