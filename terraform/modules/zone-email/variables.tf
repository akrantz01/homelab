variable "zone_id" {
  type        = string
  description = "The ID of the zone to create the records in"
}

variable "dmarc" {
  type        = string
  description = "The DMARC policy record, without quotes"
}

variable "fastmail" {
  type        = bool
  default     = false
  description = "Whether the domain receives and sends mail through Fastmail"
}

variable "proton" {
  type = object({
    verification = string
    dkim_host    = string
  })
  default     = null
  description = "The Proton verification token and the per-domain host its DKIM keys are published under"
}

variable "postmark" {
  type = object({
    dkim = object({
      selector = string
      key      = string
    })
    previous_dkim = optional(object({
      selector = string
      key      = string
    }))
  })
  default     = null
  description = "The current Postmark DKIM key, and the previous one while Postmark verifies a rotation"
}

variable "simplelogin" {
  type = object({
    verification = string
  })
  default     = null
  description = "The SimpleLogin verification token"
}
