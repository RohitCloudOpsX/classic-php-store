variable "alarm_name" {
  description = "Name of the CloudWatch alarm"
  type        = string
  default     = "HighCPUAlarm"
}

variable "auto_scaling_group_name" {
  description = "Auto Scaling group name to monitor"
  type        = string
}

variable "threshold" {
  description = "CPU utilization threshold"
  type        = number
  default     = 80
}

variable "evaluation_periods" {
  description = "Number of periods to evaluate"
  type        = number
  default     = 2
}

variable "period" {
  description = "Period in seconds"
  type        = number
  default     = 300
}

variable "comparison_operator" {
  description = "Comparison operator for alarm"
  type        = string
  default     = "GreaterThanThreshold"
}

variable "sns_topic_arn" {
  description = "SNS topic ARN for alarm notifications"
  type        = string
}
