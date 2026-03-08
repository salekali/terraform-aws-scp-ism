locals {
  # Enforce Classification tag on key resource types
  enforced_actions = [
    "ec2:RunInstances",
    "ec2:CreateVolume",
    "s3:CreateBucket",
    "rds:CreateDBInstance",
    "rds:CreateDBCluster",
    "lambda:CreateFunction",
    "ecs:CreateCluster",
    "eks:CreateCluster",
  ]

  valid_classifications = [
    "OFFICIAL",
    "OFFICIAL:Sensitive",
    "PROTECTED",
  ]

  policy_json = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "DenyMissingClassificationTag"
        Effect    = "Deny"
        Action    = local.enforced_actions
        Resource  = "*"
        Condition = {
          Null = {
            "aws:RequestTag/Classification" = "true"
          }
          ArnNotLike = {
            "aws:PrincipalARN" = var.exemption_arns
          }
        }
      },
      {
        Sid       = "DenyInvalidClassificationTag"
        Effect    = "Deny"
        Action    = local.enforced_actions
        Resource  = "*"
        Condition = {
          "ForAnyValue:StringNotEquals" = {
            "aws:RequestTag/Classification" = local.valid_classifications
          }
          ArnNotLike = {
            "aws:PrincipalARN" = var.exemption_arns
          }
        }
      },
    ]
  })
}

resource "aws_organizations_policy" "this" {
  name        = "${var.name_prefix}-tag-enforcement"
  description = "Enforce Classification tag on key resources (${var.classification})"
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
  for_each  = toset(var.target_ou_ids)
  policy_id = aws_organizations_policy.this.id
  target_id = each.value
}
