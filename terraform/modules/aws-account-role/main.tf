terraform {
  required_providers {
    time = {
      source  = "hashicorp/time"
      version = "0.14.2"
    }
  }
}

resource "time_sleep" "this" {
  create_duration = "60s"

  triggers = {
    account_id = var.account_id
  }
}
