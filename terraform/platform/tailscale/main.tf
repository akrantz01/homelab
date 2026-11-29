terraform {
  required_providers {
    tailscale = {
      source  = "tailscale/tailscale"
      version = "0.30.0"
    }
  }
}

locals {
  admin = "alex@krantz.dev"

  group_members = {
    admins = [local.admin]
    stash  = [local.admin]
  }

  groups = { for name, _ in local.group_members : name => "group:${name}" }

  tag_owners = {
    homelab = [local.groups.admins]
    stash   = [local.groups.admins]
    tailfed = [local.groups.admins]
  }

  tags = { for name, _ in local.tag_owners : name => "tag:${name}" }
}

resource "tailscale_acl" "policy" {
  acl = jsonencode({
    groups    = { for name, members in local.group_members : local.groups[name] => members }
    tagOwners = { for name, owners in local.tag_owners : local.tags[name] => owners }

    grants = [
      # Users can connect to their own devices
      {
        src = ["autogroup:member"]
        dst = ["autogroup:self"]
        ip  = ["*"]
      },
      # Admins can access homelab via SSH
      {
        src = [local.groups.admins]
        dst = [local.tags.homelab]
        ip  = ["tcp:22"]
      },
      # Stash users can access stash
      {
        src = [local.groups.stash]
        dst = ["svc:stash"]
        ip  = ["tcp:443"]
      },
      # Homelab devices can get tailfed OIDC tokens
      {
        src = [local.tags.homelab]
        dst = [local.tags.tailfed]
        ip  = ["tcp:80", "tcp:443"]
      },
    ]

    ssh = [
      # Users can SSH into their own devices
      {
        action = "check"
        src    = ["autogroup:member"]
        dst    = ["autogroup:self"]
        users  = ["autogroup:nonroot"]
      },
      # Admins can SSH into homelab devices
      {
        action = "check"
        src    = [local.groups.admins]
        dst    = [local.tags.homelab]
        users  = ["autogroup:nonroot"]
      },
    ]

    nodeAttrs = [
      # Only tailfed can use Funnel
      {
        target = [local.tags.tailfed]
        attr   = ["funnel"]
      },
    ]

    autoApprovers = {
      services = {
        "svc:stash" = [local.tags.stash]
      }
    }

    tests = [
      {
        src    = local.admin
        accept = ["${local.tags.homelab}:22", "svc:stash:443"]
        deny   = ["${local.tags.homelab}:443", "${local.tags.tailfed}:22", "${local.tags.tailfed}:443"]
      },
      {
        src    = local.tags.homelab
        accept = ["${local.tags.tailfed}:80", "${local.tags.tailfed}:443"]
        deny   = ["${local.tags.homelab}:22", "${local.tags.tailfed}:22", "svc:stash:443"]
      },
      {
        src  = local.tags.tailfed
        deny = ["${local.tags.homelab}:22", "${local.tags.homelab}:443", "svc:stash:443"]
      },
    ]

    sshTests = [
      {
        src   = local.admin
        dst   = [local.tags.homelab]
        check = ["alex"]
        deny  = ["root"]
      },
      {
        src  = local.tags.tailfed
        dst  = [local.tags.homelab]
        deny = ["alex", "root"]
      },
    ]
  })
}

resource "tailscale_tailnet_settings" "tailnet" {
  acls_externally_managed_on = true

  users_approval_on                           = true
  users_role_allowed_to_join_external_tailnet = "admin"

  devices_approval_on       = true
  devices_auto_updates_on   = true
  devices_key_duration_days = 180

  https_enabled   = true
  route_selection = "active-passive-failover"

  network_flow_logging_on        = false
  posture_identity_collection_on = false
}
