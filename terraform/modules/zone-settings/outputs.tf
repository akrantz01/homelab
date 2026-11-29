output "setting_ids" {
  value       = keys(local.settings)
  description = "The IDs of every setting managed for the zone"
}
