variable "name" {
  type        = string
  description = "Name for the OTC resources being created."
}

variable "description" {
  type        = string
  description = "Description of the created resources. Default: \"Created by terraform for user/group <var.name>.\""
  default     = null
}

variable "roles" {
  type        = set(string)
  default     = []
  description = "Roles assigned by name to the user/group. Roles must exist and be within the same project scope as the provider."
}

variable "role_ids" {
  type        = set(string)
  default     = []
  description = "Roles assigned by id to the user/group. Roles must exist and be within the same project scope as the provider."

  validation {
    condition     = length(var.roles) + length(var.role_ids) > 0
    error_message = "At least one role must be given in roles or role_ids."
  }

  validation {
    condition     = length(setintersection(var.role_ids, [for role in data.opentelekomcloud_identity_role_v3.roles : role.id])) == 0
    error_message = "A role is given both by name in roles and by id in role_ids."
  }
}

variable "create_group" {
  type        = bool
  description = "Can be used to disable creation of a group and assign the user and the roles to an existing one."
  default     = true
}

variable "all_projects" {
  type        = bool
  description = "Whether to assign role for all existing and future projects within the OTC domain."
  default     = false
}
