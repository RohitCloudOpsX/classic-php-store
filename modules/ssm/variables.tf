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
  description = "IAM ssm db profile"
  default     = "ec2-ssm-db-profile"
}