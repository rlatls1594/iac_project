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

resource "aws_elasticache_subnet_group" "redis_subnet_group" {
  name       = "${var.name}-subnet-group"
  subnet_ids = var.subnet_ids
  description = "Subnet group for Redis"

  tags = var.tags
}

# resource "aws_elasticache_replication_group" "redis" {
#   replication_group_id          = "${var.name}-replication-group"
#   replication_group_description = "Redis replication group"
#   engine                        = "redis"
#   engine_version                = var.engine_version
#   node_type                     = var.node_type
#   num_cache_clusters             = var.num_cache_clusters
#   parameter_group_name           = var.parameter_group_name
#   port                          = 6379
#   automatic_failover_enabled     = var.automatic_failover_enabled
#   multi_az_enabled               = var.multi_az_enabled
#   transit_encryption_enabled     = var.transit_encryption_enabled
#   at_rest_encryption_enabled     = var.at_rest_encryption_enabled
#   subnet_group_name              = aws_elasticache_subnet_group.redis_subnet_group.name
#   security_group_ids             = [aws_security_group.redis_sg.id]

#   tags = var.tags
# }
