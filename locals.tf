locals {
  # Merge break-glass + additional exemptions into a single list
  all_exemption_arns = concat(
    var.break_glass_role_patterns,
    var.additional_exemption_arns,
  )

  # Classification tier flags (cumulative)
  is_official           = true # Always true - base tier
  is_official_sensitive = contains(["OFFICIAL_SENSITIVE", "PROTECTED"], var.classification_level)
  is_protected          = var.classification_level == "PROTECTED"

  # Naming
  name_prefix = "${var.prefix}-${lower(replace(var.classification_level, "_", "-"))}"
}
