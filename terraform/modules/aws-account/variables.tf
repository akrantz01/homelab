variable "name" {
  type        = string
  description = "The name of the member account"
}

variable "email_tag" {
  type        = string
  description = "The tag in the plus-addressed email of the member account's root user"
}

variable "parent_id" {
  type        = string
  description = "The ID of the organization root or organizational unit holding the account"
}
