locals {
  policy_json = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "QuarantineDenyAll"
        Effect    = "Deny"
        Action    = "*"
        Resource  = "*"
        Condition = {
          ArnNotLike = {
            "aws:PrincipalARN" = var.exemption_arns
          }
        }
      },
    ]
  })
}

resource "aws_organizations_policy" "this" {
  name        = "${var.name_prefix}-quarantine"
  description = "Deny all actions for quarantined/new accounts pending security baseline"
  type        = "SERVICE_CONTROL_POLICY"
  content     = local.policy_json

  lifecycle {
    postcondition {
      condition     = length(self.content) <= 5120
      error_message = "SCP exceeds 5,120 character limit (${length(self.content)} chars)."
    }
  }
}

resource "aws_organizations_policy_attachment" "this" {
  for_each  = toset(var.quarantine_ou_ids)
  policy_id = aws_organizations_policy.this.id
  target_id = each.value
}
