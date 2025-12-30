output "function_arn" {
  description = "ARN of the Lambda function"
  value       = aws_lambda_function.auto_tagger.arn
}

output "function_name" {
  description = "Name of the Lambda function"
  value       = aws_lambda_function.auto_tagger.function_name
}

output "log_group_name" {
  description = "Name of the CloudWatch Log Group"
  value       = aws_cloudwatch_log_group.lambda_logs.name
}
