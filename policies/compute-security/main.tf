locals {
  all_statements = concat(
    # Base: require IMDSv2 for all tiers
    [
      {
        Sid       = "DenyIMDSv1"
        Effect    = "Deny"
        Action    = "ec2:RunInstances"
        Resource  = "arn:aws:ec2:*:*:instance/*"
        Condition = {
          StringNotEquals = {
            "ec2:MetadataHttpTokens" = "required"
          }
          ArnNotLike = {
            "aws:PrincipalARN" = var.exemption_arns
          }
        }
      },
      {
        Sid       = "DenyIMDSv1Modification"
        Effect    = "Deny"
        Action    = "ec2:ModifyInstanceMetadataOptions"
        Resource  = "*"
        Condition = {
          StringNotEquals = {
            "ec2:MetadataHttpTokens" = "required"
          }
          ArnNotLike = {
            "aws:PrincipalARN" = var.exemption_arns
          }
        }
      },
    ],
    # PROTECTED tier: deny public AMI sharing
    var.is_protected ? [
      {
        Sid    = "DenyPublicAMISharing"
        Effect = "Deny"
        Action = "ec2:ModifyImageAttribute"
        Resource = "*"
        Condition = {
          StringEquals = {
            "ec2:Add/group" = "all"
          }
          ArnNotLike = {
            "aws:PrincipalARN" = var.exemption_arns
          }
        }
      },
    ] : [],
    # PROTECTED tier: deny public snapshot sharing
    var.is_protected ? [
      {
        Sid    = "DenyPublicSnapshotSharing"
        Effect = "Deny"
        Action = "ec2:ModifySnapshotAttribute"
        Resource = "*"
        Condition = {
          StringEquals = {
            "ec2:Add/group" = "all"
          }
          ArnNotLike = {
            "aws:PrincipalARN" = var.exemption_arns
          }
        }
      },
    ] : [],
  )

  policy_json = jsonencode({
    Version   = "2012-10-17"
    Statement = local.all_statements
  })
}

resource "aws_organizations_policy" "this" {
  name        = "${var.name_prefix}-compute-security"
  description = "Compute security - enforce IMDSv2, instance restrictions (${var.classification})"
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
