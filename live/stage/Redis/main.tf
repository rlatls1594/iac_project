# main.tf

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  backend "s3" {
    bucket         = "myterraform-bucket-state-lake"
    key            = "stage/redis/terraform.tfstate"
    region         = "ap-northeast-2"
    profile        = "admin_user"
    dynamodb_table = "myTerraform-bucket-lock-lake"
    encrypt        = true
  }

}

provider "aws" {
  region  = "ap-northeast-2"
  profile = "admin_user"
}



module "redis" {
  source              = "../../../modules/aws-redis" # 모듈 경로
  name                = "my-redis-cluster"
  vpc_id = data.terraform_remote_state.vpc_remote_data.outputs.vpc_id
  allowed_cidr_blocks = ["192.168.0.0/16"]
  subnet_ids          = data.terraform_remote_state.vpc_remote_data.outputs.private_subnets
  tags                = { "Environment" = "prod", "Name" = "my-redis-cluster" }
  # engine_version            = "6.x"
  node_type = "cache.t3.micro"
  # num_cache_clusters        = 2
  parameter_group_name = "default.redis6.x"
  # automatic_failover_enabled = true
  # multi_az_enabled          = true
  transit_encryption_enabled = false
  at_rest_encryption_enabled = false
}

# output "redis_security_group_id" {
#   description = "The ID of the Redis Security Group"
#   value       = module.redis.redis_sg_id
# }

# output "redis_subnet_group_name" {
#   description = "The name of the Redis Subnet Group"
#   value       = module.redis.redis_subnet_group_name
# }

# output "redis_replication_group_id" {
#   description = "The ID of the Redis Replication Group"
#   value       = module.redis.redis_replication_group_id
# }

