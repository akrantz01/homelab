resource "aws_organizations_organizational_unit" "projects" {
  name      = "Projects"
  parent_id = local.root_id
}
