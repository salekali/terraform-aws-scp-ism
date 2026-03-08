output "policy_id" {
  description = "The ID of the logging protection SCP"
  value       = aws_organizations_policy.this.id
}

output "policy_arn" {
  description = "The ARN of the logging protection SCP"
  value       = aws_organizations_policy.this.arn
}

output "policy_json" {
  description = "The JSON content of the logging protection SCP"
  value       = local.policy_json
}
