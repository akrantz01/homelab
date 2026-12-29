resource "aws_iam_openid_connect_provider" "github" {
  provider = aws.identity

  url = "https://token.actions.githubusercontent.com"

  client_id_list = ["sts.amazonaws.com"]
}
