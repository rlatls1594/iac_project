
terraform {
  backend "s3" {
    bucket         = "myterraform-bucket-state-lake"
    key            = "stage/rds/terraform.tfstate"
    region         = "ap-northeast-2"
    profile        = "admin_user"
    dynamodb_table = "myTerraform-bucket-lock-lake"
    encrypt        = true
  }
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region  = "ap-northeast-2"
  profile = "admin_user"
}




data "terraform_remote_state" "vpc_remote_data" {
  backend = "s3"
  config = {
    bucket  = "myterraform-bucket-state-lake"
    key     = "stage/vpc/terraform.tfstate"
    region  = "ap-northeast-2"
    profile = "admin_user"
  }
}

module "app1_db" {
  source = "../../../modules/aws-rds"

  # VPC 정보
  vpc_id = data.terraform_remote_state.vpc_remote_data.outputs.vpc_id
  # vpc_id2 = "vpc-047d414f7c03068ee"

  # 모듈 변수 전달
  environment = var.environment
  identifier  = "${var.environment}-app1-db"
  db_name     = "webdb"
  db_username = "admin"
  db_password = "RDSterraform123!" # 당장은 하드코딩 가능
  db_port     = 3306

  engine            = "mysql"
  engine_version    = "5.7"
  instance_class    = "db.t3.micro"
  allocated_storage = 5
  multi_az          = false

  skip_final_snapshot                 = false
  iam_database_authentication_enabled = true
  family                              = "mysql5.7"
  parameters                          = [] # 파라미터 무시
  major_engine_version                = "5.7"

  # 네트워크
  db_subnet_group_name   = data.terraform_remote_state.vpc_remote_data.outputs.database_subnet_group
  subnet_ids             = data.terraform_remote_state.vpc_remote_data.outputs.database_subnets
  vpc_security_group_ids = [] # 모듈 내에서 SG 생성하고 module.rds_sg_id로 관리

  # 태그
  tags = {
    Environment = var.environment
    Project     = "app1"
  }
}

# 모듈 내부에서 생성된 SG를 외부에서 쓰고 싶으면 아래처럼 출력
output "app1_db_sg_id" {
  value = module.app1_db.rds_sg_id
}




# ###############################################################
# module "app1_db" {
#   source                              = "github.com/lagohosu/Terraform_Project_RDS"
#   identifier                          = "stage-app1-db" # 식별이름 : 알파벳 소문자, 하이픈만 사용가능
#   engine                              = "mysql"
#   engine_version                      = "5.7"
#   instance_class                      = "db.t3.micro"
#   allocated_storage                   = 5
#   multi_az                            = false      # 선택사항 (사용 : true)
#   iam_database_authentication_enabled = true       # IAM 계정 RDS 인증 사용
#   manage_master_user_password         = false      # SecretManager: True(기본값) / Password:false
#   skip_final_snapshot                 = true       # RDS Instance 삭제 시 Snapshot 생성여부 결정
#   family                              = "mysql5.7" # DB parameter group (Required Option)
#   parameters = [
#     {
#       name  = "character_set_client"
#       value = "utf8mb4"
#     },
#     {
#       name  = "character_set_server"
#       value = "utf8mb4"
#     }
#   ]

#   major_engine_version = "5.7" # DB option group (Required Option) Engine마다 지원하는 옵션이 다르다. 
#   db_name              = "webdb"
#   username             = "admin"
#   password             = "RDSterraform123!" # Env or Secret Manager 사용권장!
#   port                 = "3306"
#   # DB subnet group & DB Security-Group
#   db_subnet_group_name   = data.terraform_remote_state.vpc_remote_data.outputs.database_subnet_group
#   subnet_ids             = data.terraform_remote_state.vpc_remote_data.outputs.database_subnets
#   vpc_security_group_ids = [data.terraform_remote_state.vpc_remote_data.outputs.RDS_SG]
# }


# ######################################################## 
