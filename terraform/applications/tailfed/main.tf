terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "8.12.0"
    }
    tailscale = {
      source  = "tailscale/tailscale"
      version = "0.30.0"
    }
  }
}

locals {
  tags = ["tag:tailfed"]
}

data "google_project" "current" {}

resource "tailscale_federated_identity" "tailfed" {
  description = "tailfed"
  scopes      = ["auth_keys"]
  tags        = local.tags
  issuer      = "https://accounts.google.com"
  subject     = module.tailfed.service_account_unique_id
}

module "tailfed" {
  source = "github.com/akrantz01/tailfed//terraform/gcp?ref=main"

  project        = data.google_project.current.project_id
  server_version = "nightly"

  tailscale_client_id = tailscale_federated_identity.tailfed.id
  tailscale_audience  = tailscale_federated_identity.tailfed.audience
  tailscale_tags      = local.tags

  ssh_via_iap = true

  settings = {
    log-level = "info"

    signing = {
      backend = "file"
      file = {
        paths = [
          {
            path     = "/var/lib/tailfed-server/es256.pem"
            generate = "ES256"
          },
          {
            path     = "/var/lib/tailfed-server/rs256.pem"
            generate = "RS256"
          }
        ]
      }
    }

    token = {
      default-profile = "default"
      profiles = {
        default = {
          audience = "tailfed"
          validity = "5m"
        }

        aws = {
          audience = "sts.amazonaws.com"
          validity = "1h"
        }
      }
    }
  }
}
