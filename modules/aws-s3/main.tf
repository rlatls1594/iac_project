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


# AWS S3 Bucket 생성 및 라이프사이클 설정
resource "aws_s3_bucket" "terraform_state" {
  bucket = "myterraform-bucket-state-lake-${var.environment}"
  tags = {
    Name = "terraform_state_${var.environment}"
  }
  force_destroy = true
}

/* resource "aws_s3_bucket" "terraform_state" {
  bucket = "myterraform-bucket-state-lake"
  tags = {
    Name = "terraform_state"
  }
  lifecycle {
    #prevent_destroy = true
  }
  force_destroy = true
} */


# S3 Bucket에서 사용할 KMS 리소스 정의
resource "aws_kms_key" "terraform_state_kms" {
  description             = "terraform_state_kms"
  deletion_window_in_days = 7
}


# S3 Bucket 암호화 (KMS 인증 방식 사용)
resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state_sec" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.terraform_state_kms.arn
      sse_algorithm     = "aws:kms"
    }
  }
}


# S3 Bucket 버전 관리
resource "aws_s3_bucket_versioning" "terraform_state_ver" {
  bucket = aws_s3_bucket.terraform_state.id
  versioning_configuration {
    status = "Enabled"
  }
}


# DynamoDB : AWS의 분산형 KEY-Value 저장소
resource "aws_dynamodb_table" "terraform_locks" {
  name         = var.dynamodb_table_name
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }
  # DynamoDB 테이블 생성 (Primary KEY : "LockID")
  # DynamoDB의 잠금기능을 사용하기 위해서는 반드시 위 제약조건을 정의
}

/* resource "aws_dynamodb_table" "terraform_locks" {
  name         = "myTerraform-bucket-lock-lake"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }
  # DynamoDB 테이블 생성 (Primary KEY : "LockID")
  # DynamoDB의 잠금기능을 사용하기 위해서는 반드시 위 제약조건을 정의
} */