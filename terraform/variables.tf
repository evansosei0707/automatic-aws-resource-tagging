variable "aws_region" {
  description = "AWS region for resource deployment"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
  default     = "auto-tagging"
}

variable "required_tags" {
  description = "Map of required tag keys and their default values"
  type        = map(string)
  default = {
    Environment = "Development"
    Owner       = "DevOps"
    Project     = "AutoTagging"
    CostCenter  = "Shared"
  }
}

variable "lambda_timeout" {
  description = "Lambda function timeout in seconds"
  type        = number
  default     = 60
}

variable "lambda_memory_size" {
  description = "Lambda function memory size in MB"
  type        = number
  default     = 256
}

variable "config_snapshot_frequency" {
  description = "AWS Config snapshot delivery frequency"
  type        = string
  default     = "TwentyFour_Hours"
}

variable "remediation_retry_attempts" {
  description = "Maximum number of remediation retry attempts"
  type        = number
  default     = 5
}

variable "remediation_retry_interval" {
  description = "Retry interval in seconds for remediation"
  type        = number
  default     = 60
}
