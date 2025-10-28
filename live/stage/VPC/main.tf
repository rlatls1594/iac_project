terraform {
  backend "s3" {
    bucket         = "myterraform-bucket-state-lake"
    key            = "stage/vpc/terraform.tfstate"
    region         = "ap-northeast-2"
    profile        = "admin_user"
    dynamodb_table = "myTerraform-bucket-lock-lake-stage"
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

module "vpc" {
  source           = "../../../modules/aws-vpc"
  environment     = "stage"
  cidr             = "192.168.0.0/16"
  public_subnets   = ["192.168.1.0/24", "192.168.2.0/24"]
  private_subnets  = ["192.168.10.0/24", "192.168.20.0/24", "192.168.30.0/24", "192.168.40.0/24", "192.168.70.0/24"]
  database_subnets = ["192.168.50.0/24", "192.168.60.0/24"]
}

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

output "bastionhost_ip" {
  value       = module.vpc.bastionhost_ip
  description = "BastionHost IP Address Output"
}

output "bastionhost_sg_id" {
  value       = module.vpc.bastionhost_sg_id
  description = "Security group ID for Bastion host"
}