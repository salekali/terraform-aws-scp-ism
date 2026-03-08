################################################################################
# Full-Org Example: Multi-tier deployment
# OFFICIAL + OFFICIAL:Sensitive + PROTECTED
################################################################################

provider "aws" {
  region = "ap-southeast-2"
}

locals {
  break_glass_roles = [
    "arn:aws:iam::*:role/BreakGlass*",
    "arn:aws:iam::*:role/OrganizationAdmin*",
  ]

  automation_roles = [
    "arn:aws:iam::*:role/AWSControlTowerExecution",
    "arn:aws:iam::*:role/stacksets-exec-*",
  ]
}

################################################################################
# OFFICIAL Tier
################################################################################

module "ism_official" {
  source = "../../"

  classification_level      = "OFFICIAL"
  prefix                    = "ism"
  break_glass_role_patterns = local.break_glass_roles
  additional_exemption_arns = local.automation_roles
  target_ou_ids             = ["ou-xxxx-official"]
  quarantine_ou_ids         = ["ou-xxxx-quarantine"]

  allowed_regions = ["ap-southeast-2", "ap-southeast-4"]
}

################################################################################
# OFFICIAL:Sensitive Tier
################################################################################

module "ism_official_sensitive" {
  source = "../../"

  classification_level      = "OFFICIAL_SENSITIVE"
  prefix                    = "ism"
  break_glass_role_patterns = local.break_glass_roles
  additional_exemption_arns = local.automation_roles
  target_ou_ids             = ["ou-xxxx-sensitive"]
  quarantine_ou_ids         = []

  allowed_regions = ["ap-southeast-2", "ap-southeast-4"]

  # Quarantine only needed once at the org level
  enable_quarantine = false
}

################################################################################
# PROTECTED Tier
################################################################################

module "ism_protected" {
  source = "../../"

  classification_level      = "PROTECTED"
  prefix                    = "ism"
  break_glass_role_patterns = local.break_glass_roles
  additional_exemption_arns = local.automation_roles
  target_ou_ids             = ["ou-xxxx-protected"]
  quarantine_ou_ids         = []

  # PROTECTED: restrict to Sydney only
  allowed_regions = ["ap-southeast-2"]

  # Quarantine only needed once at the org level
  enable_quarantine = false
}

################################################################################
# Outputs
################################################################################

output "official_policy_arns" {
  description = "OFFICIAL tier policy ARNs"
  value       = module.ism_official.all_policy_arns
}

output "official_sensitive_policy_arns" {
  description = "OFFICIAL:Sensitive tier policy ARNs"
  value       = module.ism_official_sensitive.all_policy_arns
}

output "protected_policy_arns" {
  description = "PROTECTED tier policy ARNs"
  value       = module.ism_protected.all_policy_arns
}
