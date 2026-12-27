output "org_onboarding_id" {
  description = "The AWS Organization Onboarding ID from CCE (use this ID when adding accounts to the organization)"
  value       = try(idsec_cce_aws_organization.create_org[0].id, null)
}

output "cce_scan_role_arn" {
  description = "IAM role ARN for CCE organization scanning (deployed in Management Account only)"
  value       = try(module.cce[0].deployed_resources.main, null)
}

output "dpa_role_arn" {
  description = "IAM role ARN for Secure Infrastructure Access (SIA) - note: output name uses 'dpa' for backward compatibility"
  value       = try(module.sia[0].deployed_resources.main, null)
}

output "sca_role_arn" {
  description = "IAM role ARN for Secure Cloud Access"
  value       = try(module.sca[0].deployed_resources.main, null)
}

output "secrets_hub_role_arn" {
  description = "IAM role ARN for Secrets Hub"
  value       = try(module.secrets_hub[0].deployed_resources.main, null)
}

output "cds_management_role_arn" {
  description = "IAM role ARN for CDS in the management account (read-only IAM Identity Center access)"
  value       = try(module.cds[0].deployed_resources.management, null)
}

output "cds_member_role_arn" {
  description = "IAM role ARN that CDS uses to read IAM policies in the management account"
  value       = try(module.cds[0].deployed_resources.main, null)
}

