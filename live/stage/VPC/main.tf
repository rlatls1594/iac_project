terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket = "my-terraform-state"
    key    = "stage/vpc/terraform.tfstate"
    region = "ap-northeast-2"
  }
}

provider "aws" {
  region  = "ap-northeast-2"
  profile = "admin_user"
}

module "vpc" {
  source   = "../../modules/aws-vpc"
  env      = "stage"
  vpc_cidr = "10.10.0.0/16"
}
