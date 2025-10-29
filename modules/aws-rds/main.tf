# RDS 인스턴스 생성
module "rds" {
  source  = "terraform-aws-modules/rds/aws"
  version = "6.1.1"

  # RDS 기본 설정
  identifier                          = "${var.environment}-app1-db"
  engine                              = "mysql"
  engine_version                      = "5.7"
  instance_class                       = "db.t3.micro"
  allocated_storage                    = 5
  multi_az                             = false
  iam_database_authentication_enabled  = true
  manage_master_user_password          = false
  skip_final_snapshot                  = false

  # DB 파라미터 그룹
  family          = "mysql5.7"
  parameters = [
    { name = "character_set_client", value = "utf8mb4" },
    { name = "character_set_server", value = "utf8mb4" }
  ]
  major_engine_version = "5.7"

  # DB 정보 (변수로 직접 전달)
  db_name   = var.db_name
  username  = var.db_username
  password  = var.db_password  # ✅ 수정됨
  port      = var.db_port

  # 네트워크
  db_subnet_group_name   = data.terraform_remote_state.vpc_remote_data.outputs.database_subnet_group
  subnet_ids             = data.terraform_remote_state.vpc_remote_data.outputs.database_subnets
  vpc_security_group_ids = [aws_security_group.rds.id]  # ✅ 수정됨

  # 태그
  tags = {
    Environment = var.environment
    Project     = "app1"
  }
}

# RDS용 Security Group
resource "aws_security_group" "rds" {
  name        = "${var.environment}-rds-sg"
  description = "Security group for RDS"
  vpc_id = var.vpc_id #"vpc-047d414f7c03068ee"

  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["10.10.0.0/16"]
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

