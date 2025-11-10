data "aws_route53_zone" "selected" {
  zone_id = "Z0459401285JOV5X169ZT" # 실제 Terraform에서 생성한 호스팅 영역 zone_id
}



data "aws_lb" "helm_alb" {
  name = "my-eks-alb-helm" # 실제 ALB 이름으로 교체
}

data "terraform_remote_state" "cloudfront" {
  backend = "s3"
  config = {
    bucket  = "myterraform-bucket-state-lake"
    key     = "stage/cloudfront_waf/terraform.tfstate"
    region  = "ap-northeast-2"
    profile = "admin_user"
  }
}

