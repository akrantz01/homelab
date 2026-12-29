output "state_bucket" {
  value = {
    name   = data.aws_s3_bucket.state.bucket
    arn    = data.aws_s3_bucket.state.arn
    region = data.aws_s3_bucket.state.region
  }
  description = "The bucket holding Terraform state"
}

output "state_encryption_key_arn" {
  value       = data.aws_kms_key.state.arn
  description = "The ARN of the key encrypting Terraform state"
}
