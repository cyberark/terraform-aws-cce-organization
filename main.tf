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
    time = {
      source  = "hashicorp/time"
      version = "~> 0.9"
    }
  }
}

data "aws_caller_identity" "current" {}

data "idsec_cce_aws_tenant_service_details" "get_tenant_data" {}

locals {
  account_id                 = data.aws_caller_identity.current.account_id
  deploy_prefix              = "CCE"
  tenant_id                  = data.idsec_cce_aws_tenant_service_details.get_tenant_data.tenant_id
  role_external_id           = "${local.deploy_prefix}-${local.tenant_id}"
  organization_display_name  = var.display_name == null ? var.organization_id : var.display_name
  at_least_1_service_enabled = var.sca.enable || var.sia.enable || var.secrets_hub.enable || var.cds.enable
  sca_service_region         = var.sca.enable ? data.idsec_cce_aws_tenant_service_details.get_tenant_data.services_details.sca.service_region : null

  # Validation: Ensure this module is deployed from Management Account
  is_management_account = local.account_id == var.management_account_id

  # Build services list using flatten to avoid concat boolean to string conversion issues
  services_list = flatten([
    var.sia.enable ? [{
      service_name = "dpa"
      version      = "0.0.2"
      resources    = { DpaRoleArn = module.sia[0].deployed_resources.main }
    }] : [],

    var.sca.enable ? [{
      service_name = "sca"
      version      = "0.0.7"
      resources = {
        scaPowerRoleArn               = module.sca[0].deployed_resources.main,
        ssoEnable                     = tostring(var.sca.sso_enable),
        ssoRegion                     = var.sca.sso_enable ? var.sca.sso_region : null
        addPermissionsToManageCluster = var.sca.add_permissions_to_manage_cluster
        enableExtendedCliSessions     = var.sca.enable_extended_cli_sessions
      }
    }] : [],

    var.secrets_hub.enable ? [{
      service_name = "secrets_hub"
      version      = "0.0.9"
      resources = {
        "SecretsHubCustomerAccessRole" = module.secrets_hub[0].deployed_resources.main,
        "SecretsHubGlobalRole"         = data.idsec_cce_aws_tenant_service_details.get_tenant_data.services_details.secrets_hub.global_role_arn
      }

    }] : [],

    var.cds.enable ? [{
      service_name = "cds"
      version      = "0.0.2"
      resources = {
        AWSAccountId                = local.account_id
        CDSManagementAccountRoleArn = module.cds[0].deployed_resources.management
        CDSMemberAccountRoleArn     = module.cds[0].deployed_resources.main
        ManagementAccountIdIfInOrg  = var.management_account_id
        cdsServiceRegion            = data.idsec_cce_aws_tenant_service_details.get_tenant_data.services_details.cds.service_region
        ssoRegion                   = var.cds.sso_region
      }
    }] : []
  ])
}

# Fail early if not deploying from Management Account
resource "terraform_data" "validate_management_account" {
  input = local.is_management_account
  count = local.at_least_1_service_enabled ? 1 : 0

  lifecycle {
    precondition {
      condition     = local.is_management_account
      error_message = <<-EOT
        ERROR: This module must be deployed from the AWS Management Account.
        Expected Management Account ID: ${var.management_account_id}
        Current Account ID: ${local.account_id}
        
        For member accounts, use the separate "add account" module instead.
      EOT
    }
  }
}

module "cce" {
  source                         = "./modules/cce"
  deploy_prefix                  = local.deploy_prefix
  cce_aws_account_number         = data.idsec_cce_aws_tenant_service_details.get_tenant_data.services_details.cce.service_account_id
  cross_account_role_external_id = local.role_external_id
  count                          = local.at_least_1_service_enabled ? 1 : 0
}

module "secrets_hub" {
  source                        = "./modules/secrets_hub"
  cyberark_secrets_hub_role_arn = data.idsec_cce_aws_tenant_service_details.get_tenant_data.services_details.secrets_hub.global_role_arn
  secrets_manager_regions       = var.secrets_hub.secrets_manager_regions != null ? var.secrets_hub.secrets_manager_regions : []
  secrets_hub_origin_ip         = data.idsec_cce_aws_tenant_service_details.get_tenant_data.services_details.secrets_hub.origin_ip
  account_id                    = local.account_id
  tenant_id                     = local.tenant_id
  count                         = var.secrets_hub.enable != false ? 1 : 0
}

module "sia" {
  source                 = "./modules/sia"
  dpa_service_account_id = data.idsec_cce_aws_tenant_service_details.get_tenant_data.services_details.dpa.service_account_id
  tenant_id              = local.tenant_id
  count                  = var.sia.enable ? 1 : 0

}

module "sca" {
  source                            = "./modules/sca"
  sca_service_stage                 = data.idsec_cce_aws_tenant_service_details.get_tenant_data.services_details.sca.service_stage
  sca_service_account_id            = data.idsec_cce_aws_tenant_service_details.get_tenant_data.services_details.sca.service_account_id
  sca_service_region                = local.sca_service_region
  tenant_id                         = local.tenant_id
  sso_enable                        = var.sca.sso_enable
  sso_region                        = var.sca.sso_enable ? var.sca.sso_region : null
  custom_role_name                  = var.sca.role_name
  add_permissions_to_manage_cluster = var.sca.add_permissions_to_manage_cluster
  enable_extended_cli_sessions      = var.sca.enable_extended_cli_sessions
  count                             = var.sca.enable ? 1 : 0
}

module "cds" {
  source                 = "./modules/cds"
  cds_service_account_id = data.idsec_cce_aws_tenant_service_details.get_tenant_data.services_details.cds.service_account_id
  tenant_id              = local.tenant_id
  management_account_id  = var.management_account_id
  create_management_role = true
  count                  = var.cds.enable ? 1 : 0
}

# Wait 10 seconds after all modules complete to allow asynchronous processes to finish
resource "time_sleep" "wait_for_modules" {
  depends_on = [
    module.cce,
    module.sia,
    module.sca,
    module.cds
  ]

  create_duration = "10s"
  count           = local.at_least_1_service_enabled ? 1 : 0
}

# Create AWS organization onboarding with CyberArk services
resource "idsec_cce_aws_organization" "create_org" {
  organization_id                = var.organization_id
  organization_display_name      = local.organization_display_name
  management_account_id          = var.management_account_id
  organization_root_id           = var.organization_root_id
  scan_organization_role_arn     = module.cce[0].deployed_resources.main
  cross_account_role_external_id = local.role_external_id
  cce_version                    = "0.0.1"
  count                          = local.at_least_1_service_enabled ? 1 : 0

  # Wait for sleep resource to complete (which waits for all modules + 10 seconds)
  depends_on = [time_sleep.wait_for_modules]

  services = local.services_list

  # Service-specific parameters (separate from resources)
  service_parameters = merge(
    # Secrets Hub parameters
    var.secrets_hub.enable != false ? {
      secrets_hub = {
        "SecretsManagerRegions" = var.secrets_hub.secrets_manager_regions
        "createStoresEnabled"   = var.secrets_hub.create_stores_enabled
      }
    } : {},
    # CDS parameters
    var.cds.enable ? {
      cds = {
        ssoRegion = var.cds.sso_region
      }
    } : {}

  )

}
