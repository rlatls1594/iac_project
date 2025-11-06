data "terraform_remote_state" "vpc_remote_data" {
  backend = "s3"
  config = {
    bucket  = "myterraform-bucket-state-lake"
    key     = "stage/vpc/terraform.tfstate"
    profile = "admin_user"
    region  = "ap-northeast-2"
  }
}
# Region 및 AWS 계정 정보
data "aws_region" "current" {}
data "aws_caller_identity" "current" {}