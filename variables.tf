variable "storage_sync_server_endpoints" {
  description = <<EOT
Map of storage_sync_server_endpoints, attributes below
Required:
    - name
    - registered_server_id
    - server_local_path
    - storage_sync_group_id
Optional:
    - cloud_tiering_enabled
    - initial_download_policy
    - local_cache_mode
    - tier_files_older_than_days
    - volume_free_space_percent
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    name                       = string
    registered_server_id       = string
    server_local_path          = string
    storage_sync_group_id      = string
    cloud_tiering_enabled      = optional(bool)
    initial_download_policy    = optional(string)
    local_cache_mode           = optional(string)
    tier_files_older_than_days = optional(number)
    volume_free_space_percent  = optional(number)
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.storage_sync_server_endpoints : (
        can(regex("^(/[^/]+/[^/]+)+$", v.storage_sync_group_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_sync_server_endpoints : (
        can(regex("^(/[^/]+/[^/]+)+$", v.registered_server_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_sync_server_endpoints : (
        length(v.server_local_path) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_sync_server_endpoints : (
        v.volume_free_space_percent == null || (v.volume_free_space_percent >= 1 && v.volume_free_space_percent <= 100)
      )
    ])
    error_message = "must be between 1 and 100"
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_sync_server_endpoints : (
        v.tier_files_older_than_days == null || (v.tier_files_older_than_days >= 1 && v.tier_files_older_than_days <= 2147483647)
      )
    ])
    error_message = "must be between 1 and 2147483647"
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_sync_server_endpoints : (
        v.initial_download_policy == null || (contains(["AvoidTieredFiles", "NamespaceOnly", "NamespaceThenModifiedFiles"], v.initial_download_policy))
      )
    ])
    error_message = "must be one of: \"AvoidTieredFiles\", \"NamespaceOnly\", \"NamespaceThenModifiedFiles\""
  }
  validation {
    condition = alltrue([
      for k, v in var.storage_sync_server_endpoints : (
        v.local_cache_mode == null || (contains(["DownloadNewAndModifiedFiles", "UpdateLocallyCachedFiles"], v.local_cache_mode))
      )
    ])
    error_message = "must be one of: \"DownloadNewAndModifiedFiles\", \"UpdateLocallyCachedFiles\""
  }
}

