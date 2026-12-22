variable "db_name" {
  description = "Database Name"
  type        = string
  default     = "app-mysql-db"
}

variable "vpc_id" {
  description = "VPC ID where the RDS instance will be deployed"
  type        = string
}

variable "private_subnet_ids" {
  description = "List of at least two private subnet IDs across different AZs"
  type        = list(string)
}

variable "app_security_group_id" {
  description = "Security group ID of the compute tier allowed to connect to RDS"
  type        = string
}
