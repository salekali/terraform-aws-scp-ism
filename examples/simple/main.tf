################################################################################
# Simple Example: Single-tier OFFICIAL deployment
################################################################################

provider "aws" {
  region = "ap-southeast-2"
}

module "ism_scp" {
  source = "../../"

  classification_level     = "OFFICIAL"
  break_glass_role_patterns = ["arn:aws:iam::*:role/BreakGlass*"]
  target_ou_ids            = ["ou-xxxx-xxxxxxxx"]

  # Defaults: ap-southeast-2 + ap-southeast-4
  # allowed_regions = ["ap-southeast-2", "ap-southeast-4"]

  # Optional: attach quarantine to a specific OU
  quarantine_ou_ids = ["ou-xxxx-quarantine"]

  # All SCPs enabled by default; disable individually if needed:
  # enable_region_deny            = true
  # enable_irap_service_allowlist = true
  # enable_encryption_at_rest     = true
  # enable_logging_protection     = true
  # enable_s3_security            = true
  # enable_iam_guardrails         = true
  # enable_network_security       = true
  # enable_database_security      = true
  # enable_compute_security       = true
  # enable_tag_enforcement        = true
  # enable_quarantine             = true
}

output "all_policy_arns" {
  value = module.ism_scp.all_policy_arns
}

output "classification" {
  value = module.ism_scp.classification_level
}
