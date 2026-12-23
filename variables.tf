variable "aws_region" {
  description = "AWS region for the deployment"
  type        = string
  default     = "us-east-1"
}

variable "name_prefix" {
  description = "Name prefix for autoscaling resources"
  type        = string
  default     = "web"
}

variable "instance_type" {
  description = "EC2 instance type for the Auto Scaling group"
  type        = string
  default     = "t3.micro"
}

variable "desired_capacity" {
  description = "Desired number of instances in the Auto Scaling group"
  type        = number
  default     = 2
}

variable "max_size" {
  description = "Maximum size of the Auto Scaling group"
  type        = number
  default     = 4
}

variable "min_size" {
  description = "Minimum size of the Auto Scaling group"
  type        = number
  default     = 1
}

variable "scaling_adjustment" {
  description = "Number of instances to add or remove when scaling"
  type        = number
  default     = 1
}

variable "key_name" {
  description = "EC2 key pair name; the matching public key must exist at terra-key.pub"
  type        = string
  default     = "terra-key"
}

