terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

locals {
  env = "prod"
}

module "myvpc" {
  source = "./modules/vpc"

  aws_region           = "us-east-1"
  vpc_cidr             = "192.168.0.0/16"
  project_name         = local.env
  public_subnet_cidrs  = ["192.168.1.0/24", "192.168.2.0/24"]
  private_subnet_cidrs = ["192.168.10.0/24", "192.168.20.0/24"]
  azs                  = ["us-east-1a", "us-east-1b"]
}

module "my-rds" {
  source = "./modules/rds"

  db_name               = "app-mysql-db"
  vpc_id                = module.myvpc.vpc_id
  private_subnet_ids    = module.myvpc.private_subnet_ids
  app_security_group_id = module.myvpc.app_security_group_id
}

module "my-ec2" {
  source = "./modules/ec2"

  instance_name      = "my-ec2"
  subnet_id          = module.myvpc.private_subnet_ids[0]
  ami_id             = data.aws_ami.ubuntu.id
  instance_type      = "t2.micro"
  security_group_ids = [module.myvpc.app_security_group_id]
  depends_on         = [module.my-rds]
}

module "my-ec2-alart" {
  source = "./modules/cloudwatch"

  alarm_name          = "HighCPUAlarm"
  instance_id         = module.my-ec2.instance_id
  threshold           = 60
  evaluation_periods  = 1
  period              = 300
  comparison_operator = "GreaterThanThreshold"
  sns_topic_arn       = ""
  depends_on          = [module.my-ec2]
}

module "myssm" {
  source = "./modules/ssm"

  iam_role_name        = "ec2-read-db-password-role"
  iam_role_policy      = "ssm-get-db-password"
  iam_instance_profile = "ec2-ssm-db-profile"

}