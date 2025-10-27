terraform {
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
  source   = "../../../modules/aws-vpc"
  # env      = "stage"
  cidr             = "10.10.0.0/16"
  public_subnets   = ["10.10.1.0/24", "10.10.2.0/24"]
  private_subnets  = ["10.10.3.0/24", "10.10.4.0/24"]
  database_subnets = ["10.10.5.0/24", "10.10.6.0/24"]
}
