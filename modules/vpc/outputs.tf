output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = aws_subnet.private[*].id
}

output "app_security_group_id" {
  description = "ID of the application instance security group"
  value       = aws_security_group.app_sg.id
}

output "alb_security_group_id" {
  description = "ID of the public ALB security group"
  value       = aws_security_group.alb_sg.id
}
