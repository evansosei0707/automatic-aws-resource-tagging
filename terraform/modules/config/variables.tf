variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
}

variable "config_role_arn" {
  description = "ARN of the IAM role for AWS Config"
  type        = string
}

variable "required_tags" {
  description = "Map of required tag keys and default values"
  type        = map(string)
}

variable "ssm_document_name" {
  description = "Name of the SSM Automation document for remediation"
  type        = string
}

variable "ssm_role_arn" {
  description = "ARN of the IAM role for SSM Automation execution (needed for remediation config)"
  type        = string
}
variable "snapshot_frequency" {
  description = "Frequency with which AWS Config delivers configuration snapshots"
  type        = string
  default     = "TwentyFour_Hours"
}

variable "remediation_retry_attempts" {
  description = "Maximum number of remediation retry attempts"
  type        = number
  default     = 5
}

variable "remediation_retry_interval" {
  description = "Retry interval in seconds between remediation attempts"
  type        = number
  default     = 60
}
