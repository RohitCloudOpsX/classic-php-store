resource "aws_cloudwatch_metric_alarm" "cpu_alarm" {
  alarm_name          = var.alarm_name
  comparison_operator = var.comparison_operator
  evaluation_periods  = var.evaluation_periods
  metric_name         = "GroupInServiceInstances"
  namespace           = "AWS/AutoScaling"
  period              = var.period
  statistic           = "Average"
  threshold           = var.threshold
  alarm_description   = "Alarm when Auto Scaling in-service instances fall below ${var.threshold}"
  actions_enabled     = true
  alarm_actions       = var.sns_topic_arn == "" ? [] : [var.sns_topic_arn]

  dimensions = {
    AutoScalingGroupName = var.auto_scaling_group_name
  }
}
