# RDS 인스턴스 주소
output "db_instance_address" {
  value       = module.rds.db_instance_address
  description = "RDS instance address"
}

# DB 엔드포인트 주소
output "db_endpoint" {
  value       = module.rds.db_instance_endpoint
  description = "RDS endpoint"
}

# DB 포트
output "db_port" {
  value       = module.rds.db_instance_port
  description = "RDS port"
}

output "rds_sg_id" {
  description = "RDS Security Group ID"
  value       = aws_security_group.rds.id
}