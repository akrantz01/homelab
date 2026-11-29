output "service_account" {
  value       = google_service_account.project.email
  description = "The email of the service account the project impersonates in GCP"
}

output "workload_identity_provider" {
  value       = google_iam_workload_identity_pool_provider.project.name
  description = "The full name of the workload identity provider the project authenticates through"
}
