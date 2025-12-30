variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
}

variable "lambda_function_name" {
  description = "Name of the Lambda function (for SSM role permissions)"
  type        = string
}

variable "config_bucket_arn" {
  description = "ARN of the S3 bucket for AWS Config delivery channel"
  type        = string
}
