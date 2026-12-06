output "vpc_id" {
  description = "ID of the CloudForge VPC"
  value       = module.networking.vpc_id
}

output "public_subnet_id" {
  description = "ID of the Public Subnet"
  value       = module.networking.public_subnet_id
}

output "private_subnet_id" {
  description = "ID of the Private Subnet"
  value       = module.networking.private_subnet_id
}

output "web_server_id" {
  description = "ID of the Web Server EC2 instance"
  value       = module.compute.web_server_id
}