terraform {
  required_providers {
    b2 = {
      source  = "Backblaze/b2"
      version = "0.15.0"
    }
    github = {
      source  = "integrations/github"
      version = "6.13.0"
    }
  }
}

locals {
  capabilities = {
    applications = [
      "deleteBuckets",
      "listBuckets",
      "readBucketEncryption",
      "readBucketLogging",
      "readBucketNotifications",
      "readBucketReplications",
      "readBucketRetentions",
      "readBuckets",
      "writeBucketEncryption",
      "writeBucketLogging",
      "writeBucketNotifications",
      "writeBucketReplications",
      "writeBucketRetentions",
      "writeBuckets",
    ]
    plan = [
      "listAllBucketNames",
      "listBuckets",
      "listKeys",
      "readBucketEncryption",
      "readBucketLogging",
      "readBucketNotifications",
      "readBucketReplications",
      "readBucketRetentions",
      "readBuckets",
    ]
  }
}

data "github_repository" "source" {
  name = "homelab"
}

resource "b2_application_key" "environment" {
  for_each = local.capabilities

  key_name     = "homelab-environment-${var.github_environments[each.key]}"
  capabilities = each.value
}

resource "github_actions_environment_variable" "key_id" {
  for_each   = local.capabilities
  repository = data.github_repository.source.name

  environment   = var.github_environments[each.key]
  variable_name = "B2_APPLICATION_KEY_ID"
  value         = b2_application_key.environment[each.key].application_key_id
}

resource "github_actions_environment_secret" "key" {
  for_each   = local.capabilities
  repository = data.github_repository.source.name

  environment = var.github_environments[each.key]
  secret_name = "B2_APPLICATION_KEY"
  value       = b2_application_key.environment[each.key].application_key
}
