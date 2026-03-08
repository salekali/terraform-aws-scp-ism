locals {
  policy_json = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "DenyS3PublicAccessBlockChange"
        Effect = "Deny"
        Action = [
          "s3:PutBucketPublicAccessBlock",
          "s3:PutAccountPublicAccessBlock",
        ]
        Resource  = "*"
        Condition = {
          ArnNotLike = {
            "aws:PrincipalARN" = var.exemption_arns
          }
        }
      },
      {
        Sid       = "DenyS3InsecureTransport"
        Effect    = "Deny"
        Action    = "s3:*"
        Resource  = "*"
        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
          ArnNotLike = {
            "aws:PrincipalARN" = var.exemption_arns
          }
        }
      },
      {
        Sid    = "DenyS3ObjectLockChange"
        Effect = "Deny"
        Action = [
          "s3:PutObjectLegalHold",
          "s3:PutObjectRetention",
          "s3:PutBucketObjectLockConfiguration",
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
  name        = "${var.name_prefix}-s3-security"
  description = "ISM-1985: Enforce S3 security controls - public access block, TLS, object lock (${var.classification})"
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
