data "opentelekomcloud_identity_project_v3" "current" {}

resource "opentelekomcloud_identity_user_v3" "user" {
  name        = var.name
  description = local.description
  enabled     = true
  pwd_reset   = null
  lifecycle {
    ignore_changes = [pwd_reset]

    precondition {
      condition     = length(var.roles) + length(var.role_ids) > 0
      error_message = "At least one role must be given in roles or role_ids."
    }

    precondition {
      condition     = length(setintersection(var.role_ids, [for role in data.opentelekomcloud_identity_role_v3.roles : role.id])) == 0
      error_message = "A role is given both by name in roles and by id in role_ids."
    }
  }
}

data "opentelekomcloud_identity_role_v3" "roles" {
  for_each = var.roles
  name     = each.key
}

# Fetch this information only, when the group is already existing...
data "opentelekomcloud_identity_group_v3" "group" {
  count = var.create_group ? 0 : 1

  name = var.name
}

# ... otherwise create the group and assign a role to it
resource "opentelekomcloud_identity_group_v3" "group" {
  count = var.create_group ? 1 : 0

  name        = var.name
  description = local.description
}

locals {
  default_description = "Created by terraform for user/group ${var.name}."
  description         = var.description == null ? local.default_description : var.description
  group_id            = var.create_group ? opentelekomcloud_identity_group_v3.group[0].id : data.opentelekomcloud_identity_group_v3.group[0].id
}

resource "opentelekomcloud_identity_role_assignment_v3" "role_to_group" {
  for_each = data.opentelekomcloud_identity_role_v3.roles

  group_id     = local.group_id
  role_id      = each.value.id
  project_id   = var.all_projects ? null : data.opentelekomcloud_identity_project_v3.current.id
  domain_id    = var.all_projects ? data.opentelekomcloud_identity_project_v3.current.domain_id : null
  all_projects = var.all_projects ? true : null
}

resource "opentelekomcloud_identity_role_assignment_v3" "role_id_to_group" {
  for_each = var.role_ids

  group_id     = local.group_id
  role_id      = each.value
  project_id   = var.all_projects ? null : data.opentelekomcloud_identity_project_v3.current.id
  domain_id    = var.all_projects ? data.opentelekomcloud_identity_project_v3.current.domain_id : null
  all_projects = var.all_projects ? true : null
}

# Add the user to the new or existing group
resource "opentelekomcloud_identity_group_membership_v3" "user_to_group" {
  group = local.group_id
  users = [opentelekomcloud_identity_user_v3.user.id]
}

# Create credentials for the user
resource "opentelekomcloud_identity_credential_v3" "user_aksk" {
  user_id     = opentelekomcloud_identity_user_v3.user.id
  description = local.description
}
