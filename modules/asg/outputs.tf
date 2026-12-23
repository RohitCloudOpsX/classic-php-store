output "cpu_target_tracking_policy_arn" {
  description = "ARN of the CPU target tracking policy"
  value       = aws_autoscaling_policy.cpu_target_tracking.arn
}

output "asg_name" {
  value = aws_autoscaling_group.main.name
}