terraform {
  backend "s3" {
    bucket         = "myterraform-bucket-state-lake"
    key            = "stage/eks/terraform.tfstate"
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

data "aws_iam_user" "EKS_Admin_ID" {
  user_name = "admin"
}

module "eks" {
  source = "../../../modules/aws-eks"
  vpc_id = data.terraform_remote_state.vpc_remote_data.outputs.vpc_id
  private_subnets   = [ 
    data.terraform_remote_state.vpc_remote_data.outputs.private_subnets[0], 
    data.terraform_remote_state.vpc_remote_data.outputs.private_subnets[1] 
    ]
  public_subnets    = data.terraform_remote_state.vpc_remote_data.outputs.public_subnets
  bastionhost_sg_id = data.terraform_remote_state.vpc_remote_data.outputs.bastionhost_sg_id
  cluster_name      = "my-eks-"
  cluster_version   = "1.30"
  cluster_admin     = data.aws_iam_user.EKS_Admin_ID.user_id
}



