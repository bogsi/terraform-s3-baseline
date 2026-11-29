# S3 baseline module

A small, reusable reference module for an S3 bucket with conservative defaults. This repository publishes the Terraform sample separately from the roussev.dev website repository.

**This is an illustrative reference implementation. It has not been applied to a client account and is not a universal production module.** Review the requirements for data classification, retention, encryption keys, replication, access patterns and account guardrails before using it.

## What it configures

- S3 Block Public Access with all four controls enabled.
- Bucket-owner-enforced object ownership (ACLs disabled).
- Default server-side encryption using S3-managed keys (SSE-S3 / AES256).
- S3 Versioning enabled.
- A bucket policy that denies insecure requests from non-AWS service principals. It also checks `aws:PrincipalIsAWSService` so service-to-service calls are not inadvertently denied when AWS redacts network context.
- `force_destroy = false`, so Terraform will not empty a bucket as part of deletion.
- Caller-supplied tags.

The module deliberately does not choose a lifecycle or retention policy. Those settings depend on how the data is used, how long it must be retained and what deletion rules apply. It also does not grant application identities access to the bucket; workload IAM permissions should be designed separately and scoped to the required bucket and prefixes.

The TLS policy checks both `aws:SecureTransport` and `aws:PrincipalIsAWSService`. AWS documents that network-specific context can be redacted for service-to-service requests, and recommends excluding AWS service principals from Deny statements that rely on those context keys. See [AWS S3 bucket policy examples](https://docs.aws.amazon.com/AmazonS3/latest/userguide/amazon-s3-policy-keys.html).

## Provider references

- [S3 bucket](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket)
- [S3 ownership controls](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_ownership_controls)
- [S3 public access block](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_public_access_block)
- [S3 server-side encryption configuration](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_server_side_encryption_configuration)
- [S3 bucket policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_policy)

## Layout

```text
terraform-s3-baseline/
├── main.tf
├── variables.tf
├── outputs.tf
├── versions.tf
├── README.md
└── example/
    ├── main.tf
    ├── variables.tf
    ├── outputs.tf
    └── terraform.tfvars.example
```

## Use the example

From the repository root:

```bash
cd example
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars and set a globally unique bucket name.
terraform init
terraform fmt -check -recursive ..
terraform validate
terraform plan
```

The example is designed for planning and review; no resources are created by these commands. Do not run `terraform apply` until the bucket name, account, Region, tags, state backend, IAM permissions and data-handling requirements have been reviewed.

## Inputs

| Name | Description | Required |
| --- | --- | --- |
| `bucket_name` | Globally unique S3 bucket name. AWS applies additional naming rules beyond the length validation in this example. | Yes |
| `tags` | Map of tags applied to the S3 bucket. | No |

## Outputs

| Name | Description |
| --- | --- |
| `bucket_name` | Bucket name |
| `bucket_arn` | Bucket ARN |
| `bucket_regional_domain_name` | Regional bucket DNS name |

## Before production use

Decide whether the workload requires a customer-managed KMS key, a lifecycle/retention policy, replication, Object Lock, access logging, event notifications or a VPC endpoint policy. Configure a remote state backend with locking and encryption in the consuming root module. Add environment-specific policy, tests and monitoring. The module is intentionally small so those decisions stay explicit rather than being hidden behind many switches.

## Validation

The GitHub Actions workflow runs Terraform formatting checks, initialises the example without a backend, and validates the configuration. It does not create AWS resources.