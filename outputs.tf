output "vpc_id" {
  description = "ID of the VPC"
  value       = module.myvpc.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = module.myvpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = module.myvpc.private_subnet_ids
}

output "application_url" {
  description = "HTTP URL for the application load balancer"
  value       = "http://${module.alb.alb_dns_name}"
}

output "autoscaling_group_name" {
  description = "Name of the application Auto Scaling group"
  value       = module.asg.asg_name
}

output "database_endpoint" {
  description = "RDS MySQL endpoint"
  value       = module.my-rds.db_endpoint
}

output "capacity_alarm_name" {
  description = "CloudWatch capacity alarm name"
  value       = module.my-ec2-alart.alarm_name
}
