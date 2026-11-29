output "zone_ids" {
  value       = { for name, zone in cloudflare_zone.zone : name => zone.id }
  description = "The IDs of the managed zones, keyed by name"
}
