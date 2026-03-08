# ISM Controls to SCP Mapping

This document maps Australian Government Information Security Manual (ISM) controls to the Service Control Policies (SCPs) implemented by this module.

## Control Matrix

| ISM Control | Description | SCP Module | Tier |
|-------------|-------------|------------|------|
| ISM-1395 | System owners of cloud-based systems restrict the geographic location of data | `region-deny` | ALL |
| ISM-1572 | System owners of cloud-based systems restrict the geographic location of offline storage | `region-deny` | ALL |
| ISM-1570 | Only IRAP-assessed cloud services are used | `irap-service-allowlist` | ALL |
| ISM-1637 | Cloud service providers and their cloud services have been assessed by an IRAP assessor | `irap-service-allowlist` | ALL (PROTECTED narrower) |
| ISM-0459 | Encryption software is used to encrypt data at rest | `encryption-at-rest` | ALL |
| ISM-0457 | Full disk encryption is implemented | `encryption-at-rest` | ALL |
| ISM-1080 | Encryption keys are protected | `encryption-at-rest` | ALL (PROTECTED requires CMK) |
| ISM-0580 | An event logging facility is used | `logging-protection` | ALL |
| ISM-0586 | Events are not modified or deleted from event logs | `logging-protection` | ALL |
| ISM-1228 | DNS and proxy logs are retained | `logging-protection` | ALL |
| ISM-1815 | Centralised event logging facility is implemented | `logging-protection` | ALL |
| ISM-1985 | S3 public access is blocked | `s3-security` | ALL |
| ISM-1173 | Multi-factor authentication is used for privileged access | `iam-guardrails` | ALL (enhanced at OFS+) |
| ISM-1175 | Multi-factor authentication is used for important data repositories | `iam-guardrails` | ALL (enhanced at OFS+) |
| ISM-1037 | Network access is restricted | `network-security` | ALL |
| ISM-1577 | Gateways are used to inspect network traffic | `network-security` | ALL (strict at PROTECTED) |
| ISM-1181 | Network management traffic is secured | `network-security` | ALL (strict at PROTECTED) |
| ISM-0465 | Database servers are not exposed to the internet | `database-security` | ALL |

## Tiering Model

### OFFICIAL (Base)
All SCPs active with base statements:
- Region deny to approved Australian regions
- IRAP service allowlist (full assessed list)
- Encryption required for EBS, S3, EFS
- CloudTrail, GuardDuty, Config, SecurityHub protection
- S3 public access block, TLS enforcement
- Root account denial, leave-organization prevention
- VPC security controls, internet gateway restrictions
- RDS encryption and public access denial
- IMDSv2 enforcement
- Classification tag enforcement

### OFFICIAL:Sensitive (Base + Enhanced IAM)
All OFFICIAL controls plus:
- MFA required for sensitive operations (CloudTrail stop/delete, MFA device changes)

### PROTECTED (All + Strict)
All OFFICIAL:Sensitive controls plus:
- Customer-managed KMS keys required for EBS encryption
- Narrower IRAP service list (excludes SageMaker, EMR, WorkSpaces, MQ)
- VPC peering denied, public subnet routing denied
- Public AMI and snapshot sharing denied
- Sydney-only region restriction (recommended)

## SCP Size Compliance

All policies are designed to stay under the AWS SCP 5,120 character limit. Each policy includes a Terraform `postcondition` lifecycle check to enforce this at plan/apply time.

## Break-Glass Exemptions

Every Deny statement includes an `ArnNotLike` condition for break-glass role patterns. This ensures emergency access is never blocked by SCPs. At least one break-glass role pattern is required by the module's input validation.

## References

- [Australian Government ISM](https://www.cyber.gov.au/resources-business-and-government/essential-cyber-security/ism)
- [AWS IRAP Assessment](https://aws.amazon.com/compliance/irap/)
- [AWS SCP Documentation](https://docs.aws.amazon.com/organizations/latest/userguide/orgs_manage_policies_scps.html)
