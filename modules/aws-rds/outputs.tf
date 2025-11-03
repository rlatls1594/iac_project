#####################################
# Outputs for RDS Primary + Replica
#####################################

output "rds_primary_endpoint" {
  description = "Primary RDS endpoint"
  value       = module.rds_primary.db_instance_endpoint
}

output "rds_primary_address" {
  description = "Primary RDS address (hostname)"
  value       = module.rds_primary.db_instance_address
}

output "rds_primary_port" {
  description = "Primary RDS port"
  value       = module.rds_primary.db_instance_port
}

output "rds_replica_endpoint" {
  description = "Replica RDS endpoint"
  value       = module.rds_replica.db_instance_endpoint
}

output "rds_replica_address" {
  description = "Replica RDS address (hostname)"
  value       = module.rds_replica.db_instance_address
}

output "rds_replica_port" {
  description = "Replica RDS port"
  value       = module.rds_replica.db_instance_port
}

output "rds_sg_id" {
  description = "RDS Security Group ID"
  value       = aws_security_group.rds.id
}
