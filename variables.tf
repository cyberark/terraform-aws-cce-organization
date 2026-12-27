# ============================================
# REQUIRED VARIABLES
# ============================================

variable "organization_id" {
  description = "The AWS organization ID."
  type        = string

  validation {
    condition     = can(regex("^o-[a-z0-9]{10,32}$", var.organization_id))
    error_message = "Organization ID must be valid format (o-xxxxxxxxxx)."
  }
}

variable "management_account_id" {
  description = <<-EOT
    The AWS management account ID.
    Note: If SCA resources are deployed in a delegated administrator account instead of the management account, enter the delegated administrator account ID.
  EOT
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.management_account_id))
    error_message = "Management Account ID must be a 12-digit AWS account ID."
  }
}

variable "organization_root_id" {
  description = "The AWS organization root account ID."
  type        = string

  validation {
    condition     = can(regex("^r-[a-z0-9]{4,32}$", var.organization_root_id))
    error_message = "Organization root ID must be valid format (r-xxxx)."
  }
}

# ============================================
# OPTIONAL CONFIGURATION
# ============================================

variable "display_name" {
  description = "The display name for the AWS organization."
  type        = string
  default     = null
}

# ============================================
# SERVICE FEATURE FLAGS
# ============================================

variable "sia" {
  description = "Configuration for the SIA (Secure Infrastructure Access / Dynamic Privileged Access) feature."
  type = object({
    enable = optional(bool, true)
  })
  default = {
    enable = false
  }
}

variable "sca" {
  description = "Configuration for the SCA (Secure Cloud Access) feature. add_permissions_to_manage_cluster stores addPermissionsToManageCluster in org onboarding parameters for member-account add-account modules (EKS permissions on mgmt account role when true). enable_extended_cli_sessions stores enableExtendedCliSessions in org onboarding parameters and attaches optional IAM OIDC-provider permissions for the AWS CLI credentials extension flow (IAM organizations only, sso_enable = false)."
  type = object({
    enable                            = optional(bool, true)
    sso_enable                        = optional(bool, false)
    sso_region                        = optional(string, null)
    role_name                         = optional(string, null)
    add_permissions_to_manage_cluster = optional(bool, false)
    enable_extended_cli_sessions      = optional(bool, false)
  })
  default = {
    enable                            = false
    sso_enable                        = false
    sso_region                        = null
    role_name                         = null
    add_permissions_to_manage_cluster = false
    enable_extended_cli_sessions      = false
  }

  validation {
    condition     = var.sca.sso_enable == false ? true : var.sca.sso_region != null
    error_message = "sso_region is required when sso_enable is set to true."
  }

  validation {
    condition     = var.sca.enable_extended_cli_sessions == false || var.sca.sso_enable == false
    error_message = "enable_extended_cli_sessions is only supported for IAM organizations; it cannot be enabled when sso_enable is true (AWS IAM Identity Center)."
  }
}

variable "secrets_hub" {
  description = "Configuration for the Secrets Hub feature."
  type = object({
    enable                  = optional(bool, true)
    secrets_manager_regions = optional(list(string), null)
    create_stores_enabled   = optional(bool, false)
  })
  default = {
    enable                  = false
    secrets_manager_regions = []
    create_stores_enabled   = false
  }
  validation {
    condition     = var.secrets_hub.enable == false ? true : (var.secrets_hub.secrets_manager_regions != null && length(var.secrets_hub.secrets_manager_regions) > 0)
    error_message = "secrets_manager_regions must not be empty when secrets_hub enable is set to true."
  }
}

variable "cds" {
  description = "CDS configuration. sso_region is the AWS region where the AWS IAM Identity Center's management account is deployed."
  type = object({
    enable     = optional(bool, true)
    sso_region = optional(string, null)
  })
  default = {
    enable     = false
    sso_region = null
  }

  validation {
    condition     = var.cds.enable == false ? true : var.cds.sso_region != null
    error_message = "`sso_region` is required when cds `enable` is set to `true`."
  }
}
