# terraform-aws-scp-ism

Terraform module that deploys AWS Service Control Policies (SCPs) enforcing the Australian Government Information Security Manual (ISM) controls across OFFICIAL, OFFICIAL:Sensitive, and PROTECTED classification levels.

## Quick Start

```hcl
module "ism_scp" {
  source = "path/to/terraform-aws-scp-ism"

  classification_level      = "OFFICIAL"
  break_glass_role_patterns = ["arn:aws:iam::*:role/BreakGlass*"]
  target_ou_ids             = ["ou-xxxx-xxxxxxxx"]
  quarantine_ou_ids         = ["ou-xxxx-quarantine"]
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.5.0 |
| aws | >= 5.0 |

## Classification Tiers

The module uses a cumulative tiering model. Higher tiers inherit all lower-tier controls and add stricter ones.

| SCP Category | OFFICIAL | OFFICIAL:Sensitive | PROTECTED |
|---|:---:|:---:|:---:|
| Region Deny | YES | YES | YES |
| IRAP Service Allowlist | YES | YES | YES (narrower) |
| Encryption at Rest | YES | YES | YES + CMK required |
| Logging Protection | YES | YES | YES |
| S3 Security | YES | YES | YES |
| IAM Guardrails (base) | YES | YES | YES |
| IAM Guardrails (enhanced) | - | YES | YES |
| Network Security (base) | YES | YES | YES |
| Network Security (strict) | - | - | YES |
| Database Security | YES | YES | YES |
| Compute Security (base) | YES | YES | YES |
| Compute Security (strict) | - | - | YES |
| Tag Enforcement | YES | YES | YES |
| Quarantine | YES | YES | YES |

## Variables

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| classification_level | ISM classification tier | `string` | - | yes |
| target_ou_ids | OU IDs to attach SCPs to | `list(string)` | `[]` | no |
| break_glass_role_patterns | ARN patterns for break-glass roles | `list(string)` | - | yes |
| additional_exemption_arns | Additional ARN patterns exempted from Deny | `list(string)` | `[]` | no |
| allowed_regions | Permitted AWS regions | `list(string)` | `["ap-southeast-2", "ap-southeast-4"]` | no |
| prefix | Naming prefix for SCP policies | `string` | `"ism"` | no |
| quarantine_ou_ids | OU IDs for quarantine policy | `list(string)` | `[]` | no |
| enable_* | Feature flags to enable/disable individual SCPs | `bool` | `true` | no |

## Outputs

| Name | Description |
|------|-------------|
| *_policy_id | Policy ID for each SCP |
| all_policy_arns | Map of policy name to ARN for all enabled SCPs |
| classification_level | Classification level used |
| allowed_regions | Allowed regions configured |

## JSON Policies

The `json/` directory contains standalone JSON policy documents with `${PLACEHOLDER}` variables. These can be used with the AWS CLI, Landing Zone Accelerator, or other non-Terraform tooling.

Replace these placeholders before use:
- `${BREAK_GLASS_ROLE_ARNS}` - Your break-glass role ARN patterns
- `${ALLOWED_REGIONS}` - Allowed AWS regions

Tier-specific variants are provided where policies differ (e.g., `encryption-at-rest-protected.json`).

## Examples

- [Simple single-tier deployment](examples/simple/)
- [Full multi-tier organization](examples/full-org/)

## ISM Controls Reference

See [docs/ISM-CONTROLS-MAPPING.md](docs/ISM-CONTROLS-MAPPING.md) for the full ISM control-to-SCP mapping matrix.

## Design Decisions

- **Break-glass exemptions**: Every Deny statement includes `ArnNotLike` for break-glass roles. At least one pattern is required.
- **SCP size limit**: Each policy stays under 5,120 characters with Terraform postcondition checks.
- **Global service exemptions**: Region deny uses `NotAction` to exempt IAM, STS, Organizations, Route 53, CloudFront, WAF, Support, etc.
- **Feature flags**: Each SCP can be individually enabled/disabled via `enable_*` variables.
