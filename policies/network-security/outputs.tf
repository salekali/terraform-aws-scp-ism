output "policy_id" {
  description = "The ID of the network security SCP"
  value       = aws_organizations_policy.this.id
}

output "policy_arn" {
  description = "The ARN of the network security SCP"
  value       = aws_organizations_policy.this.arn
}

output "policy_json" {
  description = "The JSON content of the network security SCP"
  value       = local.policy_json
}
