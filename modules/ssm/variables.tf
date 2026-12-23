variable "iam_role_name" {
  type        = string
  description = "IAM role name"
  default     = "ec2-read-db-password-role"
}

variable "iam_role_policy" {
  type        = string
  description = "IAM role policy name"
  default     = "ssm-get-db-password"
}

variable "iam_instance_profile" {
  type        = string
  description = "IAM SSM DB profile"
  default     = "ec2-ssm-db-profile"
}

variable "db_secret_arn" {
  description = "Secrets Manager ARN holding the RDS master password"
  type        = string
}