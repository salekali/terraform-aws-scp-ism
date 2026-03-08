################################################################################
# Region Deny (ISM-1395, ISM-1572)
################################################################################

module "region_deny" {
  count  = var.enable_region_deny ? 1 : 0
  source = "./policies/region-deny"

  name_prefix        = local.name_prefix
  allowed_regions    = var.allowed_regions
  exemption_arns     = local.all_exemption_arns
  target_ou_ids      = var.target_ou_ids
  classification     = var.classification_level
}

################################################################################
# IRAP Service Allowlist (ISM-1570, ISM-1637)
################################################################################

module "irap_service_allowlist" {
  count  = var.enable_irap_service_allowlist ? 1 : 0
  source = "./policies/irap-service-allowlist"

  name_prefix        = local.name_prefix
  exemption_arns     = local.all_exemption_arns
  target_ou_ids      = var.target_ou_ids
  classification     = var.classification_level
  is_protected       = local.is_protected
}

################################################################################
# Encryption at Rest (ISM-0459, ISM-0457, ISM-1080)
################################################################################

module "encryption_at_rest" {
  count  = var.enable_encryption_at_rest ? 1 : 0
  source = "./policies/encryption-at-rest"

  name_prefix        = local.name_prefix
  exemption_arns     = local.all_exemption_arns
  target_ou_ids      = var.target_ou_ids
  classification     = var.classification_level
  is_protected       = local.is_protected
}

################################################################################
# Logging Protection (ISM-0580, ISM-0586, ISM-1228, ISM-1815)
################################################################################

module "logging_protection" {
  count  = var.enable_logging_protection ? 1 : 0
  source = "./policies/logging-protection"

  name_prefix        = local.name_prefix
  exemption_arns     = local.all_exemption_arns
  target_ou_ids      = var.target_ou_ids
  classification     = var.classification_level
}

################################################################################
# S3 Security (ISM-1985)
################################################################################

module "s3_security" {
  count  = var.enable_s3_security ? 1 : 0
  source = "./policies/s3-security"

  name_prefix        = local.name_prefix
  exemption_arns     = local.all_exemption_arns
  target_ou_ids      = var.target_ou_ids
  classification     = var.classification_level
}

################################################################################
# IAM Guardrails (ISM-1173, ISM-1175)
################################################################################

module "iam_guardrails" {
  count  = var.enable_iam_guardrails ? 1 : 0
  source = "./policies/iam-guardrails"

  name_prefix            = local.name_prefix
  exemption_arns         = local.all_exemption_arns
  target_ou_ids          = var.target_ou_ids
  classification         = var.classification_level
  is_official_sensitive  = local.is_official_sensitive
}

################################################################################
# Network Security (ISM-1037, ISM-1577, ISM-1181)
################################################################################

module "network_security" {
  count  = var.enable_network_security ? 1 : 0
  source = "./policies/network-security"

  name_prefix        = local.name_prefix
  exemption_arns     = local.all_exemption_arns
  target_ou_ids      = var.target_ou_ids
  classification     = var.classification_level
  is_protected       = local.is_protected
}

################################################################################
# Database Security (ISM-0459, ISM-0465)
################################################################################

module "database_security" {
  count  = var.enable_database_security ? 1 : 0
  source = "./policies/database-security"

  name_prefix        = local.name_prefix
  exemption_arns     = local.all_exemption_arns
  target_ou_ids      = var.target_ou_ids
  classification     = var.classification_level
}

################################################################################
# Compute Security (IMDSv2, instance restrictions)
################################################################################

module "compute_security" {
  count  = var.enable_compute_security ? 1 : 0
  source = "./policies/compute-security"

  name_prefix        = local.name_prefix
  exemption_arns     = local.all_exemption_arns
  target_ou_ids      = var.target_ou_ids
  classification     = var.classification_level
  is_protected       = local.is_protected
}

################################################################################
# Tag Enforcement (Classification tagging)
################################################################################

module "tag_enforcement" {
  count  = var.enable_tag_enforcement ? 1 : 0
  source = "./policies/tag-enforcement"

  name_prefix          = local.name_prefix
  exemption_arns       = local.all_exemption_arns
  target_ou_ids        = var.target_ou_ids
  classification       = var.classification_level
}

################################################################################
# Quarantine (Deny-all for new accounts)
################################################################################

module "quarantine" {
  count  = var.enable_quarantine ? 1 : 0
  source = "./policies/quarantine"

  name_prefix        = local.name_prefix
  exemption_arns     = local.all_exemption_arns
  quarantine_ou_ids  = var.quarantine_ou_ids
}
