variable "app_service_source_control_slots" {
  description = <<EOT
Map of app_service_source_control_slots, attributes below
Required:
    - slot_id
Optional:
    - branch
    - repo_url
    - rollback_enabled
    - use_local_git
    - use_manual_integration
    - use_mercurial
    - github_action_configuration (block):
        - code_configuration (optional, block):
            - runtime_stack (required)
            - runtime_version (required)
        - container_configuration (optional, block):
            - image_name (required)
            - registry_password (optional)
            - registry_url (required)
            - registry_username (optional)
        - generate_workflow_file (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
EOT

  type = map(object({
    slot_id                = string
    branch                 = optional(string)
    repo_url               = optional(string)
    rollback_enabled       = optional(bool)
    use_local_git          = optional(bool)
    use_manual_integration = optional(bool)
    use_mercurial          = optional(bool)
    github_action_configuration = optional(object({
      code_configuration = optional(object({
        runtime_stack   = string
        runtime_version = string
      }))
      container_configuration = optional(object({
        image_name        = string
        registry_password = optional(string)
        registry_url      = string
        registry_username = optional(string)
      }))
      generate_workflow_file = optional(bool)
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.app_service_source_control_slots : (
        can(regex("^(/[^/]+/[^/]+)+$", v.slot_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_source_control_slots : (
        v.repo_url == null || (length(v.repo_url) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_source_control_slots : (
        v.branch == null || (length(v.branch) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_source_control_slots : (
        v.github_action_configuration == null || (v.github_action_configuration.code_configuration == null || (contains(["dotnetcore", "spring", "tomcat", "node", "python"], v.github_action_configuration.code_configuration.runtime_stack)))
      )
    ])
    error_message = "must be one of: \"dotnetcore\", \"spring\", \"tomcat\", \"node\", \"python\""
  }
  validation {
    condition = alltrue([
      for k, v in var.app_service_source_control_slots : (
        v.github_action_configuration == null || (v.github_action_configuration.code_configuration == null || (length(v.github_action_configuration.code_configuration.runtime_version) > 0))
      )
    ])
    error_message = "must not be empty"
  }
}

