# prod 환경과 stage 환경에서 각각 S3 사용을 위해 고정된 이름을 변수처리
variable "environment" {
  description = "Environment name (e.g. stage or prod)"
  type        = string
}

# S3 Bucket 이름 변수 처리
variable "s3_bucket_name" {
  description = "The name of the S3 bucket for Terraform state storage"
  type        = string
}

# DynamoDB table 이름 변수 처리
variable "dynamodb_table_name" {
  description = "DynamoDB table name for Terraform state locking"
  type        = string
}