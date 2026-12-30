include "root" {
  path = find_in_parent_folders("root.hcl")
}

include "provider_github" {
  path = find_in_parent_folders("providers/github.hcl")
}
