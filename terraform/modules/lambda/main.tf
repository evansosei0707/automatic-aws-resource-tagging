data "archive_file" "lambda_zip" {
  type        = "zip"
  source_dir  = "${path.root}/lambda_src"
  output_path = "${path.module}/auto_tagger.zip"
  excludes    = ["__pycache__", "*.pyc"]
}

resource "aws_cloudwatch_log_group" "lambda_logs" {
  name              = "/aws/lambda/${var.project_name}-auto-tagger"
  retention_in_days = 7

  tags = {
    Name = "${var.project_name}-lambda-logs"
  }
}

resource "aws_lambda_function" "auto_tagger" {
  filename         = data.archive_file.lambda_zip.output_path
  function_name    = "${var.project_name}-auto-tagger"
  role             = var.lambda_role_arn
  handler          = "auto_tagger.lambda_handler"
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
  runtime          = "python3.9"
  timeout          = var.lambda_timeout
  memory_size      = var.lambda_memory_size

  environment {
    variables = {
      REQUIRED_TAGS = jsonencode(var.required_tags)
    }
  }

  tags = {
    Name = "${var.project_name}-auto-tagger"
  }

  depends_on = [
    aws_cloudwatch_log_group.lambda_logs
  ]
}
