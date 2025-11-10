variable "domain_name" {
  type        = string
  description = "Root domain name"
}

variable "cloudfront_domain_name" {
  type        = string
  description = "CloudFront distribution domain name"
}

variable "root_acm_validation_name" {
  type        = string
  description = "ACM validation CNAME for root domain"
}

variable "root_acm_validation_value" {
  type        = string
  description = "ACM validation value for root domain"
}

variable "www_acm_validation_name" {
  type        = string
  description = "ACM validation CNAME for www subdomain"
}

variable "www_acm_validation_value" {
  type        = string
  description = "ACM validation value for www subdomain"
}


# variable "domain_name" {
#   description = "도메인 이름 (예: withgod.click)"
#   type        = string
# }

# # ALB 정보
# variable "root_alb_dns_name" {
#   description = "루트 도메인이 연결될 ALB의 DNS 이름"
#   type        = string
# }
# variable "root_alb_zone_id" {
#   description = "루트 도메인 ALB의 HostedZone ID"
#   type        = string
# }
# variable "www_alb_dns_name" {
#   description = "www 도메인이 연결될 ALB의 DNS 이름"
#   type        = string
# }
# variable "www_alb_zone_id" {
#   description = "www 도메인 ALB의 HostedZone ID"
#   type        = string
# }

# # ACM 검증용 CNAME
# variable "root_acm_validation_name" {
#   description = "루트 도메인 ACM 검증용 CNAME 이름"
#   type        = string
# }
# variable "root_acm_validation_value" {
#   description = "루트 도메인 ACM 검증용 CNAME 값"
#   type        = string
# }
# variable "www_acm_validation_name" {
#   description = "www 도메인 ACM 검증용 CNAME 이름"
#   type        = string
# }
# variable "www_acm_validation_value" {
#   description = "www 도메인 ACM 검증용 CNAME 값"
#   type        = string
# }
