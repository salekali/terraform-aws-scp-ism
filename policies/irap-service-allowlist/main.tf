locals {
  # IRAP-assessed services allowed at OFFICIAL/OFFICIAL:Sensitive
  # This is a representative list; adjust per current AWS IRAP assessment
  base_allowed_services = [
    "a4b:*",
    "access-analyzer:*",
    "acm:*",
    "apigateway:*",
    "application-autoscaling:*",
    "athena:*",
    "autoscaling:*",
    "backup:*",
    "cloudformation:*",
    "cloudfront:*",
    "cloudtrail:*",
    "cloudwatch:*",
    "codebuild:*",
    "codecommit:*",
    "codedeploy:*",
    "codepipeline:*",
    "cognito-identity:*",
    "cognito-idp:*",
    "config:*",
    "directconnect:*",
    "dynamodb:*",
    "ebs:*",
    "ec2:*",
    "ecr:*",
    "ecs:*",
    "eks:*",
    "elasticache:*",
    "elasticfilesystem:*",
    "elasticloadbalancing:*",
    "elasticmapreduce:*",
    "es:*",
    "events:*",
    "firehose:*",
    "fsx:*",
    "glacier:*",
    "glue:*",
    "guardduty:*",
    "health:*",
    "iam:*",
    "inspector:*",
    "kinesis:*",
    "kms:*",
    "lambda:*",
    "logs:*",
    "macie2:*",
    "mq:*",
    "organizations:*",
    "ram:*",
    "rds:*",
    "redshift:*",
    "route53:*",
    "route53resolver:*",
    "s3:*",
    "sagemaker:*",
    "secretsmanager:*",
    "securityhub:*",
    "servicecatalog:*",
    "shield:*",
    "sns:*",
    "sqs:*",
    "ssm:*",
    "sts:*",
    "support:*",
    "transfer:*",
    "transitgateway:*",
    "trustedadvisor:*",
    "waf:*",
    "waf-regional:*",
    "wafv2:*",
    "workspaces:*",
    "xray:*",
  ]

  # PROTECTED tier: narrower list excluding some services
  protected_denied_extras = [
    "sagemaker:*",
    "elasticmapreduce:*",
    "workspaces:*",
    "mq:*",
  ]

  allowed_services = var.is_protected ? [
    for svc in local.base_allowed_services :
    svc if !contains(local.protected_denied_extras, svc)
  ] : local.base_allowed_services

  policy_json = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "DenyNonIRAPServices"
        Effect    = "Deny"
        NotAction = local.allowed_services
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
  name        = "${var.name_prefix}-irap-service-allowlist"
  description = "ISM-1570/ISM-1637: Restrict to IRAP-assessed AWS services only (${var.classification})"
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
