# aws_security_group: Redis 보안 그룹 설정
resource "aws_security_group" "redis_sg" {
  name        = "${var.name}-sg"
  description = "Security group for Redis"
  vpc_id      = var.vpc_id

  ingress {
    description = "Allow Redis inbound traffic"
    from_port   = 6379
    to_port     = 6379
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidr_blocks
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    var.tags,
    { Name = "${var.name}-sg" }
  )
}

# aws_elasticache_subnet_group: Redis 서브넷 그룹 설정
resource "aws_elasticache_subnet_group" "redis_subnet_group" {
  name        = "${var.name}-subnet-group"
  subnet_ids  = var.subnet_ids
  description = "Subnet group for Redis"

  tags = var.tags
}

# #단일 클러스터 사용
# resource "aws_elasticache_cluster" "redis" {
#   cluster_id           = "my-redis-cluster"
#   engine               = "redis"
#   engine_version       = "6.x"
#   node_type            = "cache.t3.micro"
#   num_cache_nodes      = 1
#   parameter_group_name = "default.redis6.x"
#   port                 = 6379
#   subnet_group_name    = aws_elasticache_subnet_group.redis_subnet_group.name
#   security_group_ids   = [aws_security_group.redis_sg.id]

#   tags = {
#     "Environment" = "prod"
#     "Name"        = "my-redis-cluster"
#   }
# }




resource "aws_elasticache_replication_group" "redis" {
  replication_group_id       = "${var.name}-replication-group"
  description                = "Redis replication group"
  engine                     = "valkey" 
  engine_version             = "7.2" #var.engine_version
  node_type                  = var.node_type
  num_cache_clusters         = var.num_cache_clusters
  # parameter_group_name       = var.parameter_group_name
  port                       = 6379
  automatic_failover_enabled = var.automatic_failover_enabled
  multi_az_enabled           = var.multi_az_enabled
  transit_encryption_enabled = var.transit_encryption_enabled
  at_rest_encryption_enabled = var.at_rest_encryption_enabled
  subnet_group_name          = aws_elasticache_subnet_group.redis_subnet_group.name
  security_group_ids         = [aws_security_group.redis_sg.id]

  tags = var.tags
}
