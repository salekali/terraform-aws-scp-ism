################################################################################
# Policy IDs
################################################################################

output "region_deny_policy_id" {
  description = "ID of the region deny SCP"
  value       = var.enable_region_deny ? module.region_deny[0].policy_id : null
}

output "irap_service_allowlist_policy_id" {
  description = "ID of the IRAP service allowlist SCP"
  value       = var.enable_irap_service_allowlist ? module.irap_service_allowlist[0].policy_id : null
}

output "encryption_at_rest_policy_id" {
  description = "ID of the encryption at rest SCP"
  value       = var.enable_encryption_at_rest ? module.encryption_at_rest[0].policy_id : null
}

output "logging_protection_policy_id" {
  description = "ID of the logging protection SCP"
  value       = var.enable_logging_protection ? module.logging_protection[0].policy_id : null
}

output "s3_security_policy_id" {
  description = "ID of the S3 security SCP"
  value       = var.enable_s3_security ? module.s3_security[0].policy_id : null
}

output "iam_guardrails_policy_id" {
  description = "ID of the IAM guardrails SCP"
  value       = var.enable_iam_guardrails ? module.iam_guardrails[0].policy_id : null
}

output "network_security_policy_id" {
  description = "ID of the network security SCP"
  value       = var.enable_network_security ? module.network_security[0].policy_id : null
}

output "database_security_policy_id" {
  description = "ID of the database security SCP"
  value       = var.enable_database_security ? module.database_security[0].policy_id : null
}

output "compute_security_policy_id" {
  description = "ID of the compute security SCP"
  value       = var.enable_compute_security ? module.compute_security[0].policy_id : null
}

output "tag_enforcement_policy_id" {
  description = "ID of the tag enforcement SCP"
  value       = var.enable_tag_enforcement ? module.tag_enforcement[0].policy_id : null
}

output "quarantine_policy_id" {
  description = "ID of the quarantine SCP"
  value       = var.enable_quarantine ? module.quarantine[0].policy_id : null
}

################################################################################
# Policy ARNs
################################################################################

output "all_policy_arns" {
  description = "Map of policy name to ARN for all enabled SCPs"
  value = merge(
    var.enable_region_deny ? { region_deny = module.region_deny[0].policy_arn } : {},
    var.enable_irap_service_allowlist ? { irap_service_allowlist = module.irap_service_allowlist[0].policy_arn } : {},
    var.enable_encryption_at_rest ? { encryption_at_rest = module.encryption_at_rest[0].policy_arn } : {},
    var.enable_logging_protection ? { logging_protection = module.logging_protection[0].policy_arn } : {},
    var.enable_s3_security ? { s3_security = module.s3_security[0].policy_arn } : {},
    var.enable_iam_guardrails ? { iam_guardrails = module.iam_guardrails[0].policy_arn } : {},
    var.enable_network_security ? { network_security = module.network_security[0].policy_arn } : {},
    var.enable_database_security ? { database_security = module.database_security[0].policy_arn } : {},
    var.enable_compute_security ? { compute_security = module.compute_security[0].policy_arn } : {},
    var.enable_tag_enforcement ? { tag_enforcement = module.tag_enforcement[0].policy_arn } : {},
    var.enable_quarantine ? { quarantine = module.quarantine[0].policy_arn } : {},
  )
}

################################################################################
# Classification Metadata
################################################################################

output "classification_level" {
  description = "The classification level this module was deployed with"
  value       = var.classification_level
}

output "allowed_regions" {
  description = "The allowed regions configured for this deployment"
  value       = var.allowed_regions
}
