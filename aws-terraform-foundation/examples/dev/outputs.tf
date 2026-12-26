output "vpc_id" {
  value       = module.network.vpc_id
  description = "Created VPC ID."
}

output "public_subnet_ids" {
  value       = module.network.public_subnet_ids
  description = "Created public subnet IDs."
}

output "private_subnet_ids" {
  value       = module.network.private_subnet_ids
  description = "Created private subnet IDs."
}
