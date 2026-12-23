terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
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

  aws_region           = var.aws_region
  vpc_cidr             = "192.168.0.0/16"
  project_name         = local.env
  public_subnet_cidrs  = ["192.168.1.0/24", "192.168.2.0/24"]
  private_subnet_cidrs = ["192.168.10.0/24", "192.168.20.0/24"]
  azs                  = ["${var.aws_region}a", "${var.aws_region}b"]
}

module "alb" {
  source = "./modules/alb"

  vpc_id            = module.myvpc.vpc_id
  public_subnet_ids = module.myvpc.public_subnet_ids
  alb_sg_id         = module.myvpc.alb_security_group_id
  project_name      = "web-alb"
  environment       = local.env
}

module "my-rds" {
  source = "./modules/rds"

  db_name               = "appdb"
  vpc_id                = module.myvpc.vpc_id
  private_subnet_ids    = module.myvpc.private_subnet_ids
  app_security_group_id = module.myvpc.app_security_group_id
}

module "myssm" {
  source = "./modules/ssm"

  db_secret_arn = module.my-rds.db_secret_arn
}

module "asg" {
  source = "./modules/asg"

  name_prefix           = var.name_prefix
  image_id              = data.aws_ami.ubuntu.id
  instance_type         = var.instance_type
  desired_capacity      = var.desired_capacity
  max_size              = var.max_size
  min_size              = var.min_size
  target_group_arn      = module.alb.target_group_arn
  scaling_adjustment    = var.scaling_adjustment
  private_subnet_ids    = module.myvpc.private_subnet_ids
  key_name              = var.key_name
  ec2_sg_id             = module.myvpc.app_security_group_id
  instance_profile_name = module.myssm.instance_profile_name
  aws_region            = var.aws_region
  db_secret_arn         = module.my-rds.db_secret_arn
  db_host               = module.my-rds.db_address
  db_name               = "appdb"
  db_user               = "admin"
}

module "my-ec2-alart" {
  source = "./modules/cloudwatch"

  alarm_name              = "NoInServiceInstancesAlarm"
  auto_scaling_group_name = module.asg.asg_name
  threshold               = 1
  evaluation_periods      = 2
  period                  = 300
  comparison_operator     = "LessThanThreshold"
  sns_topic_arn           = ""
}
