output "db_endpoint" {
  description = "Connection endpoint for the RDS instance"
  value       = aws_db_instance.main.endpoint
}

output "db_address" {
  description = "DNS address for the RDS instance"
  value       = aws_db_instance.main.address
}

output "db_secret_arn" {
  description = "ARN of the AWS Secrets Manager secret holding the master password"
  value       = aws_db_instance.main.master_user_secret[0].secret_arn
}
