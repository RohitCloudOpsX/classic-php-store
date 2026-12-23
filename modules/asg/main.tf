resource "aws_key_pair" "deployer" {
  key_name   = var.key_name
  public_key = file("${path.module}/../../terra-key.pub")
}

resource "aws_launch_template" "main" {
  name_prefix   = "${var.name_prefix}-lt-"
  image_id      = var.image_id
  instance_type = var.instance_type
  key_name      = var.key_name

  vpc_security_group_ids = [var.ec2_sg_id]
  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    aws_region    = var.aws_region
    db_secret_arn = var.db_secret_arn
    db_host       = var.db_host
    db_name       = var.db_name
    db_user       = var.db_user
  }))

  iam_instance_profile {
    name = var.instance_profile_name
  }
}

resource "aws_autoscaling_group" "main" {
  vpc_zone_identifier = var.private_subnet_ids
  desired_capacity    = var.desired_capacity
  max_size            = var.max_size
  health_check_type   = "ELB"
  min_size            = var.min_size
  target_group_arns   = [var.target_group_arn]
  enabled_metrics     = ["GroupInServiceInstances"]
  metrics_granularity = "1Minute"

  instance_refresh {
    strategy = "Rolling"

    preferences {
      min_healthy_percentage = 50
      instance_warmup        = 300
      skip_matching          = true
    }
  }

  launch_template {
    id      = aws_launch_template.main.id
    version = "$Latest"
  }
}

resource "aws_autoscaling_policy" "cpu_target_tracking" {
  name                   = "${var.name_prefix}-cpu-target-tracking"
  policy_type            = "TargetTrackingScaling"
  autoscaling_group_name = aws_autoscaling_group.main.name

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    target_value = 60
  }
}