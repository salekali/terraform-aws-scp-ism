locals {
  all_statements = concat(
    # Base: require encryption for EBS, S3, and EFS
    [
      {
        Sid       = "DenyUnencryptedEBSVolumes"
        Effect    = "Deny"
        Action    = "ec2:CreateVolume"
        Resource  = "*"
        Condition = {
          Bool = {
            "ec2:Encrypted" = "false"
          }
          ArnNotLike = {
            "aws:PrincipalARN" = var.exemption_arns
          }
        }
      },
      {
        Sid       = "DenyUnencryptedS3PutObject"
        Effect    = "Deny"
        Action    = "s3:PutObject"
        Resource  = "*"
        Condition = {
          StringNotEquals = {
            "s3:x-amz-server-side-encryption" = "aws:kms"
          }
          Null = {
            "s3:x-amz-server-side-encryption" = "false"
          }
          ArnNotLike = {
            "aws:PrincipalARN" = var.exemption_arns
          }
        }
      },
      {
        Sid       = "DenyUnencryptedEFS"
        Effect    = "Deny"
        Action    = "elasticfilesystem:CreateFileSystem"
        Resource  = "*"
        Condition = {
          Bool = {
            "elasticfilesystem:Encrypted" = "false"
          }
          ArnNotLike = {
            "aws:PrincipalARN" = var.exemption_arns
          }
        }
      },
    ],
    # PROTECTED tier: require customer-managed KMS keys
    var.is_protected ? [
      {
        Sid       = "DenyNonCMKEncryption"
        Effect    = "Deny"
        Action    = "ec2:CreateVolume"
        Resource  = "*"
        Condition = {
          StringNotLike = {
            "ec2:KmsKeyId" = "arn:aws:kms:*:*:key/*"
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
  name        = "${var.name_prefix}-encryption-at-rest"
  description = "ISM-0459/ISM-0457/ISM-1080: Enforce encryption at rest for storage services (${var.classification})"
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
