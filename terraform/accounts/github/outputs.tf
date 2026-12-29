output "environments" {
  value = {
    accounts     = github_repository_environment.accounts.environment
    platform     = github_repository_environment.platform.environment
    applications = github_repository_environment.applications.environment
    plan         = github_repository_environment.plan.environment
  }
  description = "The names of the GitHub environments each tier and plan sign in through"
}
