resource "local_file" "alarm_output" {
  content              = <<EOT
Alarm Name: ${aws_cloudwatch_metric_alarm.cpu_alarm.alarm_name}
Alarm ARN:  ${aws_cloudwatch_metric_alarm.cpu_alarm.arn}
Threshold:  ${var.threshold}%
Period:     ${var.period} seconds
EOT
  filename             = "${path.module}/alarm_output.txt"
  file_permission      = "0644"
  directory_permission = "0755"
}
