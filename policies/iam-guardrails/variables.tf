variable "name_prefix" {
  description = "Naming prefix for the SCP"
  type        = string
}

variable "exemption_arns" {
  description = "ARN patterns exempted from Deny statements"
  type        = list(string)
}

variable "target_ou_ids" {
  description = "OU IDs to attach this policy to"
  type        = list(string)
}

variable "classification" {
  description = "Classification level"
  type        = string
}

variable "is_official_sensitive" {
  description = "Whether the classification is OFFICIAL:Sensitive or higher (enables enhanced controls)"
  type        = bool
}
