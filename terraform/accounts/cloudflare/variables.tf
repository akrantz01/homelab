variable "cloudflare_account_id" {
  type        = string
  description = "The ID of the Cloudflare account"
}

variable "github_environments" {
  type        = map(string)
  description = "The names of the GitHub environments each tier and plan sign in through"
}
