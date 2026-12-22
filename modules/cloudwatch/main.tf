resource "aws_cloudwatch_metric_alarm" "cpu_alarm" {
  alarm_name          = var.alarm_name
  comparison_operator = var.comparison_operator
  evaluation_periods  = var.evaluation_periods
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = var.period
  statistic           = "Average"
  threshold           = var.threshold
  alarm_description   = "Alarm when CPU exceeds ${var.threshold}%"
  actions_enabled     = true
  alarm_actions       = var.sns_topic_arn == "" ? [] : [var.sns_topic_arn]

  dimensions = {
    InstanceId = var.instance_id
  }
}
