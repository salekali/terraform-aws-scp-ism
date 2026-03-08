locals {
  policy_json = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "DenyUnencryptedRDSInstances"
        Effect    = "Deny"
        Action    = "rds:CreateDBInstance"
        Resource  = "*"
        Condition = {
          Bool = {
            "rds:StorageEncrypted" = "false"
          }
          ArnNotLike = {
            "aws:PrincipalARN" = var.exemption_arns
          }
        }
      },
      {
        Sid       = "DenyUnencryptedRDSClusters"
        Effect    = "Deny"
        Action    = "rds:CreateDBCluster"
        Resource  = "*"
        Condition = {
          Bool = {
            "rds:StorageEncrypted" = "false"
          }
          ArnNotLike = {
            "aws:PrincipalARN" = var.exemption_arns
          }
        }
      },
      {
        Sid       = "DenyPublicRDSInstances"
        Effect    = "Deny"
        Action    = "rds:CreateDBInstance"
        Resource  = "*"
        Condition = {
          Bool = {
            "rds:PubliclyAccessible" = "true"
          }
          ArnNotLike = {
            "aws:PrincipalARN" = var.exemption_arns
          }
        }
      },
      {
        Sid       = "DenyPublicRDSSnapshots"
        Effect    = "Deny"
        Action    = [
          "rds:ModifyDBSnapshotAttribute",
          "rds:ModifyDBClusterSnapshotAttribute",
        ]
        Resource  = "*"
        Condition = {
          StringEquals = {
            "rds:DatabaseEngine" = ["*"]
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
  name        = "${var.name_prefix}-database-security"
  description = "ISM-0459/ISM-0465: Database security - require encryption, deny public access (${var.classification})"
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
