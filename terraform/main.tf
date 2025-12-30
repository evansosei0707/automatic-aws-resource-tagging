module "iam" {
  source = "./modules/iam"

  project_name         = var.project_name
  lambda_function_name = "${var.project_name}-auto-tagger"
  # This is a bit of a circular dependency if we use output from config module here.
  # So we will construct the ARN pattern here or allow wildcard/pass it.
  # For the IAM role policy for config, it needs bucket ARN.
  # Let's fix this by implementing a 2-stage apply or just using a separate string for now.
  # Better approach: Pass bucket name pattern or allow * for now in IAM module for simplicity
  # OR: Create bucket in Config module, output ARN, pass to IAM module? 
  # Wait, IAM module creates role for Config, Config module uses role. 
  # Config module creates Bucket. 
  # Config Role needs access to Bucket.
  # This is a classic circular dependency. 
  # Solution: Create Bucket in a separate module or root, pass ARN to Config and IAM.
  # OR: Grant permission on "arn:aws:s3:::${var.project_name}-config-bucket-*" assuming consistent naming.
  
  # We will use the wildcard pattern in IAM module matching the bucket naming convention in Config module
  config_bucket_arn    = "arn:aws:s3:::${var.project_name}-config-bucket-*"
}

module "lambda" {
  source = "./modules/lambda"

  project_name       = var.project_name
  lambda_role_arn    = module.iam.lambda_role_arn
  required_tags      = var.required_tags
  lambda_timeout     = var.lambda_timeout
  lambda_memory_size = var.lambda_memory_size
}

module "ssm" {
  source = "./modules/ssm"

  project_name        = var.project_name
  lambda_function_arn = module.lambda.function_arn
  ssm_role_arn        = module.iam.ssm_role_arn
}

module "config" {
  source = "./modules/config"

  project_name               = var.project_name
  config_role_arn            = module.iam.config_role_arn
  required_tags              = var.required_tags
  ssm_document_name          = module.ssm.document_name
  ssm_role_arn               = module.iam.ssm_role_arn
  snapshot_frequency         = var.config_snapshot_frequency
  remediation_retry_attempts = var.remediation_retry_attempts
  remediation_retry_interval = var.remediation_retry_interval
}
