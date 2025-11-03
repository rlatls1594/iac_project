terraform {
  backend "s3" {
    bucket         = "myterraform-bucket-state-lake"
    key            = "stage/route53/terraform.tfstate"
    region         = "ap-northeast-2"
    dynamodb_table = "myTerraform-bucket-lock-lake"
    encrypt        = true
    profile        = "admin_user"
  }
}

provider "aws" {
  region  = "ap-northeast-2"
  profile = "admin_user"
}

module "route53" {
  source = "../../../modules/aws-route53"

  domain_name = "withgod.click"

  # ✅ ALB 연결 (실제 DNSName, ZoneID 값 입력)
  root_alb_dns_name = "my-eks-alb-helm-1347942421.ap-northeast-2.elb.amazonaws.com"
  root_alb_zone_id  = "ZWKZPGTI48KDX"

  www_alb_dns_name = "my-eks-alb-helm-263168838.ap-northeast-2.elb.amazonaws.com"
  www_alb_zone_id  = "ZWKZPGTI48KDX"

  # ✅ ACM 검증용 CNAME (인증서 발급 시 AWS 콘솔에서 확인 가능)
  root_acm_validation_name  = "_e0cc207ed99e82ee1cdc02f1d441e985.withgod.click"
  root_acm_validation_value = "_4a4e5719da066f195fa58989803ad10d.xlfgrmvvlj.acm-validations.aws"

  www_acm_validation_name  = "_bf8d344b9e9fa4a12c7dd7009ab351ae.www.withgod.click"
  www_acm_validation_value = "_7da25a59967cf533f1e51df904e5ff94.xlfgrmvvlj.acm-validations.aws"
}
