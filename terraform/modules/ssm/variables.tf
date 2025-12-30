variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
}

variable "lambda_function_arn" {
  description = "ARN of the Lambda function to invoke"
  type        = string
}

variable "ssm_role_arn" {
  description = "ARN of the IAM role for SSM Automation execution"
  type        = string
}
