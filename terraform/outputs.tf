output "config_rule_name" {
  description = "Name of the AWS Config rule for required tags"
  value       = module.config.config_rule_name
}

output "config_bucket_name" {
  description = "S3 bucket name for AWS Config delivery channel"
  value       = module.config.config_bucket_name
}

output "lambda_function_name" {
  description = "Name of the auto-tagging Lambda function"
  value       = module.lambda.function_name
}

output "lambda_function_arn" {
  description = "ARN of the auto-tagging Lambda function"
  value       = module.lambda.function_arn
}

output "ssm_document_name" {
  description = "Name of the SSM Automation document"
  value       = module.ssm.document_name
}

output "ssm_document_arn" {
  description = "ARN of the SSM Automation document"
  value       = module.ssm.document_arn
}

output "lambda_log_group_name" {
  description = "CloudWatch log group name for Lambda function"
  value       = module.lambda.log_group_name
}
