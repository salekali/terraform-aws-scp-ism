locals {
  policy_json = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "DenyCloudTrailModification"
        Effect = "Deny"
        Action = [
          "cloudtrail:DeleteTrail",
          "cloudtrail:StopLogging",
          "cloudtrail:UpdateTrail",
          "cloudtrail:PutEventSelectors",
        ]
        Resource  = "*"
        Condition = {
          ArnNotLike = {
            "aws:PrincipalARN" = var.exemption_arns
          }
        }
      },
      {
        Sid    = "DenyGuardDutyModification"
        Effect = "Deny"
        Action = [
          "guardduty:DeleteDetector",
          "guardduty:DisassociateFromMasterAccount",
          "guardduty:UpdateDetector",
          "guardduty:DeleteMembers",
        ]
        Resource  = "*"
        Condition = {
          ArnNotLike = {
            "aws:PrincipalARN" = var.exemption_arns
          }
        }
      },
      {
        Sid    = "DenyConfigModification"
        Effect = "Deny"
        Action = [
          "config:DeleteConfigRule",
          "config:DeleteConfigurationRecorder",
          "config:DeleteDeliveryChannel",
          "config:StopConfigurationRecorder",
        ]
        Resource  = "*"
        Condition = {
          ArnNotLike = {
            "aws:PrincipalARN" = var.exemption_arns
          }
        }
      },
      {
        Sid    = "DenySecurityHubModification"
        Effect = "Deny"
        Action = [
          "securityhub:DisableSecurityHub",
          "securityhub:DeleteMembers",
          "securityhub:DisassociateFromMasterAccount",
        ]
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
  name        = "${var.name_prefix}-logging-protection"
  description = "ISM-0580/ISM-0586/ISM-1228/ISM-1815: Protect logging and monitoring services (${var.classification})"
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
