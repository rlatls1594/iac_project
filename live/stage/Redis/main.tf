# provider "aws" {
#   region = "ap-northeast-2"
# }

# module "redis" {
#   source = "../../../modules/redis"

#   name        = "prod-redis"
#   vpc_id      = "vpc-xxxxxxxx"
#   subnet_ids  = ["subnet-aaaaaaa", "subnet-bbbbbbb"]
#   allowed_cidr_blocks = ["10.0.0.0/16"]

#   node_type   = "cache.t3.micro"
#   num_cache_clusters = 1

#   tags = {
#     Environment = "prod"
#     Project     = "iac_project"
#   }
# }

# output "redis_primary_endpoint" {
#   value = module.redis.redis_primary_endpoint
# }
