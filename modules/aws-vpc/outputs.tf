output "vpc_id" {
  value       = module.vpc.vpc_id
  description = "VPC ID Output"
}

output "private_subnets_cidr_blocks" {
  value       = module.vpc.private_subnets_cidr_blocks
  description = "Private_Subnets_Cidr_Blocks Output"
}

output "database_subnets" {
  value       = module.vpc.database_subnets
  description = "Database_Subnets Output"
}

output "public_subnets" {
  value       = module.vpc.public_subnets
  description = "Database_Subnets Output"
}

output "private_subnets" {
  value       = module.vpc.private_subnets
  description = "Database_Subnets Output"
}

output "database_subnet_group" {
  value       = module.vpc.database_subnet_group
  description = "Database_Subnet_Group Output"
}

# output "bastionhost_ip" {
#   value       = aws_eip.BastionHost_eip[count.index].public_ip
#   description = "BastionHost IP Address Output"
# }

output "bastionhost_ip" {
  value       = [for eip in aws_eip.BastionHost_eip : eip.public_ip]
  description = "BastionHost IP Address List"
}


output "bastionhost_sg_id" {
  value       = module.BastionHost_SG.security_group_id
  description = "Security group ID for Bastion host"
}


output "vpn_endpoint_id" {
  description = "The ID of the VPN endpoint"
  value       = aws_ec2_client_vpn_endpoint.vpn_endpoint.id
}

output "vpn_endpoint_dns" {
  description = "The DNS of the VPN endpoint"
  value       = aws_ec2_client_vpn_endpoint.vpn_endpoint.dns_name
}
