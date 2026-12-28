data "aws_s3_bucket" "state" {
  bucket = var.state_bucket
}

data "aws_kms_key" "state" {
  key_id = var.state_encryption_key
}
