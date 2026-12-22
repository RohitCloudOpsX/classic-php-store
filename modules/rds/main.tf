# 1. DB Subnet Group (Requires at least 2 subnets in different AZs)
resource "aws_db_subnet_group" "main" {
  name       = "main-db-subnet-group"
  subnet_ids = var.private_subnet_ids # Pass your list of subnet IDs here

  tags = {
    Name = "Main DB Subnet Group"
  }
}

# 2. Security Group for the RDS Instance
resource "aws_security_group" "rds_sg" {
  name        = "rds-mysql-sg"
  description = "Allow inbound MySQL traffic from application tier"
  vpc_id      = var.vpc_id

  ingress {
    description     = "MySQL access from app security group"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [var.app_security_group_id] # Restrict access to your EC2/ECS/EKS SG
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "rds-mysql-sg"
  }
}

# 3. AWS RDS DB Instance
resource "aws_db_instance" "main" {
  identifier     = "app-mysql-db"
  engine         = "mysql"
  engine_version = "8.0"
  instance_class = "db.t3.micro"

  # Storage configuration
  allocated_storage     = 10
  max_allocated_storage = 20 # Enables storage autoscaling up to 100GB
  storage_type          = "gp3"
  storage_encrypted     = true

  # Database & Credentials
  db_name                     = "appdb"
  username                    = "admin"
  manage_master_user_password = true # Automatically stores password in AWS Secrets Manager

  # Networking
  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  publicly_accessible    = false # Keep false for security; access via bastion/app tier
  multi_az               = false # Set to true for production high availability

  # Backups & Maintenance
  backup_retention_period = 0
  skip_final_snapshot     = true  # Set to false in production to retain a final backup on destroy
  deletion_protection     = false # Set to true in production to prevent accidental deletion

  tags = {
    Name = var.db_name
  }
}
