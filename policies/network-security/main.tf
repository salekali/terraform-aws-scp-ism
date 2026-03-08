locals {
  # Build all statements via concat; each conditional adds 0 or 1 elements
  all_statements = concat(
    [
      {
        Sid    = "DenyVPCDefaultSecurityGroupIngress"
        Effect = "Deny"
        Action = [
          "ec2:AuthorizeSecurityGroupIngress",
          "ec2:AuthorizeSecurityGroupEgress",
        ]
        Resource = "arn:aws:ec2:*:*:security-group/*"
        Condition = {
          StringEquals = {
            "ec2:ResourceTag/aws:cloudformation:logical-id" = "default"
          }
          ArnNotLike = {
            "aws:PrincipalARN" = var.exemption_arns
          }
        }
      },
      {
        Sid    = "DenyDirectInternetGateway"
        Effect = "Deny"
        Action = [
          "ec2:AttachInternetGateway",
          "ec2:CreateInternetGateway",
        ]
        Resource = "*"
        Condition = {
          ArnNotLike = {
            "aws:PrincipalARN" = var.exemption_arns
          }
        }
      },
      {
        Sid    = "DenyVPCModifyDNS"
        Effect = "Deny"
        Action = [
          "ec2:ModifyVpcAttribute",
        ]
        Resource = "*"
        Condition = {
          ArnNotLike = {
            "aws:PrincipalARN" = var.exemption_arns
          }
        }
      },
    ],
    # PROTECTED tier: deny VPC peering
    var.is_protected ? [
      {
        Sid    = "DenyVPCPeering"
        Effect = "Deny"
        Action = [
          "ec2:CreateVpcPeeringConnection",
          "ec2:AcceptVpcPeeringConnection",
        ]
        Resource = "*"
        Condition = {
          ArnNotLike = {
            "aws:PrincipalARN" = var.exemption_arns
          }
        }
      },
    ] : [],
    # PROTECTED tier: deny public subnet routing
    var.is_protected ? [
      {
        Sid    = "DenyPublicSubnetRouting"
        Effect = "Deny"
        Action = [
          "ec2:CreateRoute",
          "ec2:ReplaceRoute",
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "ec2:RouteTableDestination" = "0.0.0.0/0"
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
  name        = "${var.name_prefix}-network-security"
  description = "ISM-1037/ISM-1577/ISM-1181: Network security - VPC controls, internet gateway restrictions (${var.classification})"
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
