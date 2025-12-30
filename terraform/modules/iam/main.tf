# ========================================
# Lambda Execution Role
# ========================================

resource "aws_iam_role" "lambda_role" {
  name               = "${var.project_name}-lambda-role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json

  tags = {
    Name = "${var.project_name}-lambda-role"
  }
}

data "aws_iam_policy_document" "lambda_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

# Lambda execution policy
resource "aws_iam_role_policy" "lambda_policy" {
  name   = "${var.project_name}-lambda-policy"
  role   = aws_iam_role.lambda_role.id
  policy = data.aws_iam_policy_document.lambda_permissions.json
}

data "aws_iam_policy_document" "lambda_permissions" {
  # CloudWatch Logs permissions
  statement {
    sid    = "CloudWatchLogs"
    effect = "Allow"

    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]

    resources = ["arn:aws:logs:*:*:*"]
  }

  # Resource Groups Tagging API permissions
  statement {
    sid    = "ResourceTagging"
    effect = "Allow"

    actions = [
      "tag:GetResources",
      "tag:TagResources",
      "tag:UntagResources"
    ]

    resources = ["*"]
  }

  # EC2 tagging permissions
  statement {
    sid    = "EC2Tagging"
    effect = "Allow"

    actions = [
      "ec2:CreateTags",
      "ec2:DeleteTags",
      "ec2:DescribeTags"
    ]

    resources = ["*"]
  }

  # S3 tagging permissions
  statement {
    sid    = "S3Tagging"
    effect = "Allow"

    actions = [
      "s3:GetBucketTagging",
      "s3:PutBucketTagging"
    ]

    resources = ["*"]
  }

  # RDS tagging permissions
  statement {
    sid    = "RDSTagging"
    effect = "Allow"

    actions = [
      "rds:AddTagsToResource",
      "rds:RemoveTagsFromResource",
      "rds:ListTagsForResource"
    ]

    resources = ["*"]
  }

  # Lambda tagging permissions
  statement {
    sid    = "LambdaTagging"
    effect = "Allow"

    actions = [
      "lambda:TagResource",
      "lambda:UntagResource",
      "lambda:ListTags"
    ]

    resources = ["*"]
  }
}

# ========================================
# SSM Automation Execution Role
# ========================================

resource "aws_iam_role" "ssm_automation_role" {
  name               = "${var.project_name}-ssm-automation-role"
  assume_role_policy = data.aws_iam_policy_document.ssm_assume_role.json

  tags = {
    Name = "${var.project_name}-ssm-automation-role"
  }
}

data "aws_iam_policy_document" "ssm_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["ssm.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

# SSM Automation policy
resource "aws_iam_role_policy" "ssm_policy" {
  name   = "${var.project_name}-ssm-policy"
  role   = aws_iam_role.ssm_automation_role.id
  policy = data.aws_iam_policy_document.ssm_permissions.json
}

data "aws_iam_policy_document" "ssm_permissions" {
  # Lambda invocation permissions
  statement {
    sid    = "InvokeLambda"
    effect = "Allow"

    actions = [
      "lambda:InvokeFunction"
    ]

    resources = [
      "arn:aws:lambda:*:*:function:${var.lambda_function_name}"
    ]
  }

  # PassRole permission for SSM
  statement {
    sid    = "PassRole"
    effect = "Allow"

    actions = [
      "iam:PassRole"
    ]

    resources = [
      aws_iam_role.ssm_automation_role.arn
    ]
  }
}

# ========================================
# AWS Config Service Role
# ========================================

resource "aws_iam_role" "config_role" {
  name               = "${var.project_name}-config-role"
  assume_role_policy = data.aws_iam_policy_document.config_assume_role.json

  tags = {
    Name = "${var.project_name}-config-role"
  }
}

data "aws_iam_policy_document" "config_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["config.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

# Attach AWS managed policy for Config
resource "aws_iam_role_policy_attachment" "config_policy" {
  role       = aws_iam_role.config_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWS_ConfigRole"
}

# Custom policy for Config S3 access
resource "aws_iam_role_policy" "config_s3_policy" {
  name   = "${var.project_name}-config-s3-policy"
  role   = aws_iam_role.config_role.id
  policy = data.aws_iam_policy_document.config_s3_permissions.json
}

data "aws_iam_policy_document" "config_s3_permissions" {
  statement {
    sid    = "S3BucketAccess"
    effect = "Allow"

    actions = [
      "s3:GetBucketVersioning",
      "s3:PutObject",
      "s3:GetObject"
    ]

    resources = [
      var.config_bucket_arn,
      "${var.config_bucket_arn}/*"
    ]
  }
}

# Custom policy for Config remediation (SSM)
resource "aws_iam_role_policy" "config_remediation_policy" {
  name   = "${var.project_name}-config-remediation-policy"
  role   = aws_iam_role.config_role.id
  policy = data.aws_iam_policy_document.config_remediation_permissions.json
}

data "aws_iam_policy_document" "config_remediation_permissions" {
  statement {
    sid    = "SSMAutomation"
    effect = "Allow"

    actions = [
      "ssm:StartAutomationExecution",
      "ssm:GetAutomationExecution"
    ]

    resources = ["*"]
  }

  statement {
    sid    = "PassRoleToSSM"
    effect = "Allow"

    actions = [
      "iam:PassRole"
    ]

    resources = [
      aws_iam_role.ssm_automation_role.arn
    ]
  }
}
