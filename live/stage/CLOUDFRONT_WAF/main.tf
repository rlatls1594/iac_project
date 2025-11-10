terraform {
  backend "s3" {
    bucket         = "myterraform-bucket-state-lake"
    key            = "stage/cloudfront_waf/terraform.tfstate"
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

provider "aws" {
  alias  = "global"
  region = "us-east-1"
}

# us-east-1에 ACM 발급
resource "aws_acm_certificate" "cf_cert" {
  provider          = aws.global
  domain_name       = "withgod.click"
  validation_method = "DNS"

  subject_alternative_names = [
    "www.withgod.click"
  ]

  tags = {
    Environment = "stage"
  }
}

# stage/CLOUDFRONT_WAF/main.tf
data "aws_lb" "helm_alb" {
  name = "my-eks-alb-helm"
}

# CloudFront + WAF 배포
module "cloudfront_waf" {
  source = "../../../modules/aws-cloudfrontwaf"

  # alb_origin_name        = "my-eks-alb-helm"
  # alb_origin_domain_name = "my-eks-alb-helm-2111237819.ap-northeast-2.elb.amazonaws.com"
  alb_origin_name        = data.aws_lb.helm_alb.name
  alb_origin_domain_name = data.aws_lb.helm_alb.dns_name

  acm_certificate_arn  = aws_acm_certificate.cf_cert.arn
  waf_web_acl_name     = "cf-waf-stage"
  enable_managed_rules = true
  custom_header_name   = "X-Custom-Origin-Access"
  custom_header_value  = "true"
}


# # stage/main.tf
# resource "aws_acm_certificate" "cf_cert" {
#   domain_name       = "withgod.click"
#   validation_method = "DNS"

#   subject_alternative_names = [
#     "www.withgod.click"
#   ]

#   tags = {
#     Environment = "stage"
#   }

#   provider = aws.global  # us-east-1 리전에서 발급
# }


# module "cloudfront_waf" {
#   source = "../../../modules/aws-cloudfrontwaf"

#   alb_origin_name       = "my-eks-alb-helm"
#   alb_origin_domain_name = "my-eks-alb-helm.ap-northeast-2.elb.amazonaws.com"
#   acm_certificate_arn  = aws_acm_certificate.cf_cert.arn
#   waf_web_acl_name     = "cf-waf-stage"
#   enable_managed_rules = true
#   custom_header_name   = "X-Custom-Origin-Access"
#   custom_header_value  = "true"
# }
