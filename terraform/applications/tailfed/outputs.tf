output "aws_oidc_provider" {
  value = {
    arn    = aws_iam_openid_connect_provider.tailfed.arn
    issuer = data.tailscale_device.tailfed.name
  }
  description = "The parameters required for creating an AWS role assumed using a tailfed token"
}
