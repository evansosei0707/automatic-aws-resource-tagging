output "document_name" {
  description = "Name of the SSM Automation document"
  value       = aws_ssm_document.auto_tagging.name
}

output "document_arn" {
  description = "ARN of the SSM Automation document"
  value       = aws_ssm_document.auto_tagging.arn
}
