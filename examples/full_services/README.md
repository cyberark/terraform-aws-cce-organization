# Example 2: Full Services Deployment

This example demonstrates how to enable all CyberArk services for comprehensive security coverage across your AWS organization.

## What This Example Does

* Onboards your AWS organization to CCE
* Enables **Secure Infrastructure Access (SIA)** for just-in-time access to EC2 instances
* Enables **Secure Cloud Access (SCA)** with AWS IAM Identity Center integration
* Enables **Cloud Discovery** (for discovery of cloud service entitlements) in AWS IAM Identity Center

## Prerequisites

* AWS management account credentials
* CyberArk tenant with all services enabled
* Terraform >= 1.8.5
* CyberArk `idsec` provider configured
* AWS IAM Identity Center configured (for SCA SSO integration and Cloud Discovery)

## Services Configured

### CCE

Automatically enabled - provides organization scanning and account discovery.

### SIA (Secure Infrastructure Access)

* Creates IAM role for EC2 instance discovery
* Enables just-in-time privileged access to EC2 instances
* Provides session recording and auditing

### SCA (Secure Cloud Access)

* Creates IAM role for SAML provider and role management
* **SSO Integration**: Enabled with AWS IAM Identity Center
* Enables federated access with CyberArk Identity management

### Cloud Discovery

* Creates a read-only IAM role for AWS IAM Identity Center and a role that reads IAM policies
* `cds_sso_region` is the AWS region where the AWS IAM Identity Center's management account is deployed

## Usage

1. Update the values in `terraform.tfvars`:

    ```hcl
    organization_id       = "o-1234567890"
    management_account_id = "123456789012"
    organization_root_id  = "r-abcd"
    display_name          = "My organization"
    ```

2. Initialize Terraform:

    ```bash
    terraform init
    ```

3. Review the plan:

    ```bash
    terraform plan
    ```

4. Apply the configuration:

    ```bash
    terraform apply
    ```

## What Gets Created

### In AWS

* **CCE**: IAM role in management account for organization scanning
* **SIA**: IAM role for EC2 instance discovery and access
* **SCA**: IAM role `SCARole-{account-id}-{tenant-id}`, policy `SCAPolicy-{account-id}-{tenant-id}`; `SCAPermissionsPolicy-{account-id}-{tenant-id}` when `sso_enable = false`, `SCASSOPermissionsPolicy-{account-id}-{tenant-id}` when `sso_enable = true`
* **Cloud Discovery**: IAM roles `CDSMngRole-{management-account-id}-{tenant-id}` and `CDSMemRole-{management-account-id}-{tenant-id}`, with policies `CDSMngPolicy-{management-account-id}-{tenant-id}` and `CDSMemPolicy-{management-account-id}-{tenant-id}`

### In CCE

* Organization registration with all services enabled
* Service configurations and cross-account access setup

## Outputs

This example outputs all IAM role ARNs created by the module:

* `cce_scan_role_arn`: IAM role ARN for CCE organization scanning
* `dpa_role_arn`: IAM role ARN for Secure Infrastructure Access (SIA) - note: output name uses 'dpa' for backward compatibility
* `sca_role_arn`: IAM role ARN for Secure Cloud Access
* `cds_management_role_arn`: IAM role ARN for Cloud Discovery in the management account (read-only IAM Identity Center access)
* `cds_member_role_arn`: IAM role ARN that Cloud Discovery uses to read IAM policies in the management account

## IAM Identity Center Delegated Administrator

If your organization has delegated administration of AWS IAM Identity Center to a
dedicated account, set `management_account_id` to that **delegated administrator
account ID** instead of the management account ID. SCA resources (IAM role, SAML
provider, `SCASSOPermissionsPolicy`) will be deployed in that account.

```hcl
management_account_id = "210987654321"  # delegated administrator account ID
sca_sso_region        = "us-east-1"
```

## Cost Considerations

Enabling all services will:

* Create multiple IAM roles and policies (no direct cost)
* Enable services that may have licensing costs
* Generate CloudTrail events for auditing

## Next Steps

After successful deployment:

1. Verify all services appear in your CCE console
2. Configure service-specific policies and settings
3. Set up users and access policies in CyberArk Identity management
4. Test federated access through SCA
