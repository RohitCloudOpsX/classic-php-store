output "vpc_id" {
  description = "The ID of the VPC"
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
