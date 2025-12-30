output "config_rule_name" {
  description = "Name of the AWS Config rule"
  value       = aws_config_config_rule.required_tags.name
}

output "config_bucket_name" {
  description = "Name of the S3 bucket used for Config snapshots"
  value       = aws_s3_bucket.config_bucket.id
}
