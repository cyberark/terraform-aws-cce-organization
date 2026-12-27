variable "organization_id" {
  description = "The AWS organization ID."
  type        = string
}

variable "management_account_id" {
  description = "The AWS management account ID. Note: If SCA resources are deployed in a delegated administrator account instead of a management account, enter the delegated administrator account ID."
  type        = string
}

variable "organization_root_id" {
  description = "The AWS organization root account ID."
  type        = string
}

variable "display_name" {
  description = "The display name for the AWS organization."
  type        = string
  default     = null
}

variable "sca_sso_region" {
  description = "AWS IAM Identity Center region for SCA SSO integration."
  type        = string
  default     = "us-east-1"
}


variable "cds_sso_region" {
  description = "AWS region where the AWS IAM Identity Center's management account is deployed, for CDS."
  type        = string
  default     = "us-east-1"
}
