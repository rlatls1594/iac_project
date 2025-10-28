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


# module "s3_backend" 호출 (s3_bucket_name, dynamodb_table_name)
module "s3_backend" {
  source              = "../../../modules/aws-s3"
  environment         = "stage"
  dynamodb_table_name = "myTerraform-bucket-lock-lake-stage"
  s3_bucket_name      = "myterraform-bucket-state-lake-stage"
  # S3도 같이 변수화 추천
}