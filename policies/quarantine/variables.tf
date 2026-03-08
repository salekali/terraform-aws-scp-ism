variable "name_prefix" {
  description = "Naming prefix for the SCP"
  type        = string
}

variable "exemption_arns" {
  description = "ARN patterns exempted from Deny statements"
  type        = list(string)
}

variable "quarantine_ou_ids" {
  description = "OU IDs to attach the quarantine policy to"
  type        = list(string)
}
