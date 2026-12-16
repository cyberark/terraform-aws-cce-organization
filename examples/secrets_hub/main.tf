terraform {
  required_version = ">= 1.8.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0.0"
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
  # Configure your Identity credentials here or via environment variables
  # See: https://registry.terraform.io/providers/cyberark/idsec/latest/docs
}

module "cce_org" {
  source  = "cyberark/cce-organization/aws"
  version = "0.7.0"

  # Organization configuration
  organization_id       = var.organization_id
  management_account_id = var.management_account_id
  organization_root_id  = var.organization_root_id
  display_name          = var.display_name

  # Enable Secrets Hub
  secrets_hub = {
    enable                  = true
    secrets_manager_regions = var.secrets_manager_regions
    create_stores_enabled   = var.create_stores_enabled
  }
}
