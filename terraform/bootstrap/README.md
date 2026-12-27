# Bootstrap

The minimum that lets the rest of the repository take over. It is applied only
locally, with administrator credentials (`just plan bootstrap`,
`just apply bootstrap`), and `terragrunt run --all` always skips it.

Bootstraps my homelab environment so that management via Terragrunt can take over automatically. This project should only be run locally and assumes administrator credentials are available.

The project is skipped by `terragrunt run --all` so the following commands must be used:

```
# Plan any changes
just plan boostrap

# Apply the changes
just apply bootstrap
```

| Provider   | Source                       |
| ---------- | ---------------------------- |
| AWS        | Shell                        |
| GCP        | Shell                        |
| B2         | [`secrets/bootstrap.yaml`][] |
| Cloudflare | [`secrets/bootstrap.yaml`][] |
| GitHub     | [`secrets/bootstrap.yaml`][] |
| Tailscale  | [`secrets/bootstrap.yaml`][] |

[`secrets/bootstrap.yaml`]: ../../secrets/bootstrap.yaml
