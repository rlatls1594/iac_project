# Primary RDS
module "rds_primary" {
  source  = "terraform-aws-modules/rds/aws"
  version = "6.1.1"

  identifier                          = "${var.environment}-app1-db"
  engine                              = var.engine
  engine_version                      = var.engine_version
  instance_class                      = var.instance_class
  allocated_storage                   = var.allocated_storage
  multi_az                            = var.multi_az
  iam_database_authentication_enabled = var.iam_auth
  manage_master_user_password         = false
  skip_final_snapshot                 = var.skip_final_snapshot

  backup_retention_period = 1
  backup_window = "00:00-01:00"

  allow_major_version_upgrade = true  

  # DB 파라미터 그룹
  family               = var.family
  major_engine_version = var.major_engine_version
  parameters           = var.parameters

  # DB 정보
  db_name  = var.db_name
  username = var.db_username
  password = var.db_password
  port     = var.db_port

  # 네트워크
  db_subnet_group_name   = var.db_subnet_group_name
  subnet_ids             = var.subnet_ids
  vpc_security_group_ids = [aws_security_group.rds.id]

  tags = merge(var.tags, {
    Role = "primary"
  })
}

# Read Replica
module "rds_replica" {
  source  = "terraform-aws-modules/rds/aws"
  version = "6.1.1"

  identifier          = "${var.environment}-app1-db-replica"
  replicate_source_db = module.rds_primary.db_instance_arn
  instance_class      = var.instance_class
  engine              = var.engine
  engine_version      = var.engine_version
  skip_final_snapshot = true
  publicly_accessible = false

  depends_on = [ module.rds_primary ]

  family               = "mysql8.0"
  major_engine_version = "8.0"

  allow_major_version_upgrade = true  

  db_subnet_group_name   = var.db_subnet_group_name
  subnet_ids             = var.subnet_ids
  vpc_security_group_ids = [aws_security_group.rds.id]

  tags = merge(var.tags, {
    Role = "replica"
  })
}

# Security Group
resource "aws_security_group" "rds" {
  name        = "${var.environment}-rds-sg"
  description = "Security group for RDS"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidrs
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.environment}-rds-sg"
  }
}
