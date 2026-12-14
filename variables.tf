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
  description = "Roles looked up by name and assigned to the user/group. Roles must exist and be within the same project scope as the provider."
}

variable "custom_roles" {
  type        = set(string)
  default     = []
  description = "Custom roles looked up by display name and assigned to the user/group. Roles must exist and be within the same project scope as the provider."
}

variable "create_group" {
  type        = bool
  description = "Can be used to disable creation of a group and assign the user and the roles to an existing one."
  default     = true
}

variable "all_projects" {
  type        = bool
  description = "Whether to assign the roles for all existing and future projects within the OTC domain instead of only the current project."
  default     = false
  nullable    = false
}
