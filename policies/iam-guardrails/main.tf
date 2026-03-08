locals {
  all_statements = concat(
    # Base: deny root account usage and protect IAM boundaries
    [
      {
        Sid      = "DenyRootAccountUsage"
        Effect   = "Deny"
        Action   = "*"
        Resource = "*"
        Condition = {
          StringLike = {
            "aws:PrincipalArn" = "arn:aws:iam::*:root"
          }
        }
      },
      {
        Sid      = "DenyIAMAccessKeyCreationForRoot"
        Effect   = "Deny"
        Action   = "iam:CreateAccessKey"
        Resource = "arn:aws:iam::*:root"
        Condition = {
          ArnNotLike = {
            "aws:PrincipalARN" = var.exemption_arns
          }
        }
      },
      {
        Sid      = "DenyLeaveOrganization"
        Effect   = "Deny"
        Action   = "organizations:LeaveOrganization"
        Resource = "*"
        Condition = {
          ArnNotLike = {
            "aws:PrincipalARN" = var.exemption_arns
          }
        }
      },
    ],
    # OFFICIAL:Sensitive+ enhanced: require MFA for sensitive operations
    var.is_official_sensitive ? [
      {
        Sid    = "DenyStopLoggingWithoutMFA"
        Effect = "Deny"
        Action = [
          "cloudtrail:StopLogging",
          "cloudtrail:DeleteTrail",
          "iam:DeactivateMFADevice",
          "iam:DeleteVirtualMFADevice",
        ]
        Resource = "*"
        Condition = {
          BoolIfExists = {
            "aws:MultiFactorAuthPresent" = "false"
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
  name        = "${var.name_prefix}-iam-guardrails"
  description = "ISM-1173/ISM-1175: IAM guardrails - deny root, protect boundaries (${var.classification})"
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
