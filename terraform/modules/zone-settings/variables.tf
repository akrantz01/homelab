variable "zone_id" {
  type        = string
  description = "The ID of the zone to configure"
}

variable "overrides" {
  type        = any
  default     = {}
  description = "Map of Cloudflare zone setting IDs to values, merged over the defaults"
}

variable "certificate_transparency" {
  type = object({
    enabled = bool
    emails  = optional(list(string), [])
  })
  default = {
    enabled = true
    emails  = []
  }
  description = "Whether to enable certificate transparency alerts for the zone and the recipients"
}
