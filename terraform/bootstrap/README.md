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

| Provider   | Credentials                                                                                                                                                                                                                                                                        |
| ---------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| AWS        | An administrator in the management account, from any SDK credential source                                                                                                                                                                                                         |
| GCP        | `gcloud auth application-default login` as an organization administrator who also holds Organization Policy Administrator. Once the management project (`gcp.management_project` in `config.hcl`) exists, also set `GOOGLE_BILLING_PROJECT` to it and `USER_PROJECT_OVERRIDE=true` |
| GitHub     | `GITHUB_TOKEN` of a repository administrator, e.g. from `gh auth token`                                                                                                                                                                                                            |
| Cloudflare | `CLOUDFLARE_API_TOKEN`, allowed to create account API tokens                                                                                                                                                                                                                       |
| Tailscale  | `TAILSCALE_API_KEY` of a tailnet administrator                                                                                                                                                                                                                                     |
