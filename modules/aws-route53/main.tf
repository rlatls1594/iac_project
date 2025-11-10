# Route53 Hosted Zone 생성
resource "aws_route53_zone" "main" {
  name    = var.domain_name
  comment = "Hosted Zone for ${var.domain_name}"
}

# 루트 도메인 → CloudFront 연결
resource "aws_route53_record" "root_cf" {
  zone_id = aws_route53_zone.main.zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = var.cloudfront_domain_name
    zone_id                = "Z2FDTNDATAQYW2" # CloudFront 고정 Hosted Zone ID
    evaluate_target_health = false
  }
}

# www 서브도메인 → CloudFront 연결
resource "aws_route53_record" "www_cf" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "www.${var.domain_name}"
  type    = "A"

  alias {
    name                   = var.cloudfront_domain_name
    zone_id                = "Z2FDTNDATAQYW2"
    evaluate_target_health = false
  }
}

# ACM 검증용 CNAME (루트 도메인)
resource "aws_route53_record" "acm_validation_root" {
  zone_id = aws_route53_zone.main.zone_id
  name    = var.root_acm_validation_name
  type    = "CNAME"
  ttl     = 300
  records = [var.root_acm_validation_value]
}

# ACM 검증용 CNAME (www 서브도메인)
resource "aws_route53_record" "acm_validation_www" {
  zone_id = aws_route53_zone.main.zone_id
  name    = var.www_acm_validation_name
  type    = "CNAME"
  ttl     = 300
  records = [var.www_acm_validation_value]
}


# Route53 Hosted Zone + Record 모듈

# # Hosted Zone 생성 
# resource "aws_route53_zone" "main" {
#   name = var.domain_name
#   comment = "Hosted Zone for ${var.domain_name}"
# }

# # 루트 도메인 (A + AAAA) → ALB 연결
# resource "aws_route53_record" "root_alias_a" {
#   zone_id = aws_route53_zone.main.zone_id
#   name    = var.domain_name
#   type    = "A"

#   alias {
#     name                   = var.root_alb_dns_name
#     zone_id                = var.root_alb_zone_id
#     evaluate_target_health = true
#   }
# }

# resource "aws_route53_record" "root_alias_aaaa" {
#   zone_id = aws_route53_zone.main.zone_id
#   name    = var.domain_name
#   type    = "AAAA"

#   alias {
#     name                   = var.root_alb_dns_name
#     zone_id                = var.root_alb_zone_id
#     evaluate_target_health = true
#   }
# }

# # 서브도메인 www (A + AAAA) → ALB 연결
# resource "aws_route53_record" "www_alias_a" {
#   zone_id = aws_route53_zone.main.zone_id
#   name    = "www.${var.domain_name}"
#   type    = "A"

#   alias {
#     name                   = var.www_alb_dns_name
#     zone_id                = var.www_alb_zone_id
#     evaluate_target_health = true
#   }
# }

# resource "aws_route53_record" "www_alias_aaaa" {
#   zone_id = aws_route53_zone.main.zone_id
#   name    = "www.${var.domain_name}"
#   type    = "AAAA"

#   alias {
#     name                   = var.www_alb_dns_name
#     zone_id                = var.www_alb_zone_id
#     evaluate_target_health = true
#   }
# }

# # ACM 인증서 검증용 CNAME
# resource "aws_route53_record" "acm_validation_root" {
#   zone_id = aws_route53_zone.main.zone_id
#   name    = var.root_acm_validation_name
#   type    = "CNAME"
#   ttl     = 300
#   records = [var.root_acm_validation_value]
# }

# resource "aws_route53_record" "acm_validation_www" {
#   zone_id = aws_route53_zone.main.zone_id
#   name    = var.www_acm_validation_name
#   type    = "CNAME"
#   ttl     = 300
#   records = [var.www_acm_validation_value]
# }
