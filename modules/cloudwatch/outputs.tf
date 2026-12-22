output "alarm_name" {
  description = "Name of the created CloudWatch alarm"
  value       = aws_cloudwatch_metric_alarm.cpu_alarm.alarm_name
}

output "alarm_arn" {
  description = "ARN of the created CloudWatch alarm"
  value       = aws_cloudwatch_metric_alarm.cpu_alarm.arn
}
