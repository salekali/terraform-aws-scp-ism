################################################################################
# Classification & Targeting
################################################################################

variable "classification_level" {
  description = "ISM classification tier: OFFICIAL, OFFICIAL_SENSITIVE, or PROTECTED"
  type        = string

  validation {
    condition     = contains(["OFFICIAL", "OFFICIAL_SENSITIVE", "PROTECTED"], var.classification_level)
    error_message = "classification_level must be one of: OFFICIAL, OFFICIAL_SENSITIVE, PROTECTED."
  }
}

variable "target_ou_ids" {
  description = "List of AWS Organizations OU IDs to attach SCPs to"
  type        = list(string)
  default     = []
}

variable "prefix" {
  description = "Naming prefix for all SCP policies"
  type        = string
  default     = "ism"
}

################################################################################
# Break-Glass / Exemptions
################################################################################

variable "break_glass_role_patterns" {
  description = "ARN patterns for break-glass roles exempted from all Deny statements (e.g. arn:aws:iam::*:role/BreakGlass*)"
  type        = list(string)

  validation {
    condition     = length(var.break_glass_role_patterns) > 0
    error_message = "At least one break-glass role pattern is required."
  }
}

variable "additional_exemption_arns" {
  description = "Additional ARN patterns exempted from Deny statements (e.g. automation roles)"
  type        = list(string)
  default     = []
}

################################################################################
# Allowed Regions
################################################################################

variable "allowed_regions" {
  description = "AWS regions permitted for resource deployment (ISM-1395)"
  type        = list(string)
  default     = ["ap-southeast-2", "ap-southeast-4"]

  validation {
    condition     = length(var.allowed_regions) > 0
    error_message = "At least one allowed region must be specified."
  }
}

################################################################################
# Feature Flags - Enable/Disable Individual SCPs
################################################################################

variable "enable_region_deny" {
  description = "Enable the region deny SCP (ISM-1395, ISM-1572)"
  type        = bool
  default     = true
}

variable "enable_irap_service_allowlist" {
  description = "Enable the IRAP-assessed service allowlist SCP (ISM-1570, ISM-1637)"
  type        = bool
  default     = true
}

variable "enable_encryption_at_rest" {
  description = "Enable the encryption at rest SCP (ISM-0459, ISM-0457, ISM-1080)"
  type        = bool
  default     = true
}

variable "enable_logging_protection" {
  description = "Enable the logging protection SCP (ISM-0580, ISM-0586, ISM-1228, ISM-1815)"
  type        = bool
  default     = true
}

variable "enable_s3_security" {
  description = "Enable the S3 security SCP (ISM-1985)"
  type        = bool
  default     = true
}

variable "enable_iam_guardrails" {
  description = "Enable the IAM guardrails SCP (ISM-1173, ISM-1175)"
  type        = bool
  default     = true
}

variable "enable_network_security" {
  description = "Enable the network security SCP (ISM-1037, ISM-1577, ISM-1181)"
  type        = bool
  default     = true
}

variable "enable_database_security" {
  description = "Enable the database security SCP (ISM-0459, ISM-0465)"
  type        = bool
  default     = true
}

variable "enable_compute_security" {
  description = "Enable the compute security SCP (IMDSv2, instance restrictions)"
  type        = bool
  default     = true
}

variable "enable_tag_enforcement" {
  description = "Enable the tag enforcement SCP (classification tagging)"
  type        = bool
  default     = true
}

variable "enable_quarantine" {
  description = "Enable the quarantine deny-all SCP for new accounts"
  type        = bool
  default     = true
}

################################################################################
# Quarantine
################################################################################

variable "quarantine_ou_ids" {
  description = "OU IDs to attach the quarantine (deny-all) policy to"
  type        = list(string)
  default     = []
}
