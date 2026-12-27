terraform {
  required_version = ">= 1.8.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
    idsec = {
      source  = "cyberark/idsec"
      version = "0.14.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

provider "idsec" {
  # Configure your Idira credentials here or via environment variables
  # See: https://registry.terraform.io/providers/cyberark/idsec/latest/docs
}

module "cce_org" {
  source  = "cyberark/cce-organization/aws"
  version = "0.8.0"

  # Organization configuration
  organization_id       = var.organization_id
  management_account_id = var.management_account_id
  organization_root_id  = var.organization_root_id
  display_name          = var.display_name

  # Enable SIA (Secure Infrastructure Access)
  sia = {
    enable = true
  }

  # Enable SCA (Secure Cloud Access) with SSO
  # Note: If SCA resources are deployed in a delegated administrator account instead of the management account, enter the delegated administrator account ID in the management_account_id field.
  sca = {
    enable     = true
    sso_enable = true
    sso_region = var.sca_sso_region
  }

  # Enable Cloud Discovery for AWS IAM Identity Center
  cds = {
    enable     = true
    sso_region = var.cds_sso_region
  }
}

