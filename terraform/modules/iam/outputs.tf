output "lambda_role_arn" {
  description = "ARN of the Lambda execution role"
  value       = aws_iam_role.lambda_role.arn
}

output "lambda_role_name" {
  description = "Name of the Lambda execution role"
  value       = aws_iam_role.lambda_role.name
}

output "ssm_role_arn" {
  description = "ARN of the SSM Automation execution role"
  value       = aws_iam_role.ssm_automation_role.arn
}

output "ssm_role_name" {
  description = "Name of the SSM Automation execution role"
  value       = aws_iam_role.ssm_automation_role.name
}

output "config_role_arn" {
  description = "ARN of the AWS Config service role"
  value       = aws_iam_role.config_role.arn
}

output "config_role_name" {
  description = "Name of the AWS Config service role"
  value       = aws_iam_role.config_role.name
}
