variable "iothub_device_update_instances" {
  description = <<EOT
Map of iothub_device_update_instances, attributes below
Required:
    - device_update_account_id
    - iothub_id
    - name
Optional:
    - diagnostic_enabled
    - tags
    - diagnostic_storage_account (block):
        - connection_string (required)
        - id (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    device_update_account_id = string
    iothub_id                = string
    name                     = string
    diagnostic_enabled       = optional(bool)
    tags                     = optional(map(string))
    diagnostic_storage_account = optional(object({
      connection_string = string
      id                = string
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.iothub_device_update_instances : (
        (length(v.name) >= 3 && length(v.name) <= 24) && (can(regex("^[A-Za-z0-9]+(-[A-Za-z0-9]+)*$", v.name)))
      )
    ])
    error_message = "all of: must be between 3 and 24 characters; must start with an alphanumeric, may only contain alphanumeric characters and dashes, and consecutive dashes (-) are not allowed"
  }
  validation {
    condition = alltrue([
      for k, v in var.iothub_device_update_instances : (
        v.diagnostic_storage_account == null || (length(v.diagnostic_storage_account.connection_string) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.iothub_device_update_instances : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 9 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

