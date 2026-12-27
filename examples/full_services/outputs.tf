output "cce_scan_role_arn" {
  description = "IAM role ARN for CCE organization scanning"
  value       = module.cce_org.cce_scan_role_arn
}

output "dpa_role_arn" {
  description = "IAM role ARN for Secure Infrastructure Access (SIA) - note: output name uses 'dpa' for backward compatibility"
  value       = module.cce_org.dpa_role_arn
}

output "sca_role_arn" {
  description = "IAM role ARN for Secure Cloud Access"
  value       = module.cce_org.sca_role_arn
}

output "cds_management_role_arn" {
  description = "IAM role ARN for CDS in the management account (read-only IAM Identity Center access)"
  value       = module.cce_org.cds_management_role_arn
}

output "cds_member_role_arn" {
  description = "IAM role ARN that CDS uses to read IAM policies in the management account"
  value       = module.cce_org.cds_member_role_arn
}
