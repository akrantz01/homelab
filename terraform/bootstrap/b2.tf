resource "b2_application_key" "accounts" {
  key_name     = "homelab-environment-accounts"
  capabilities = ["deleteKeys", "listKeys", "writeKeys"]
}
