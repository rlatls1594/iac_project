variable "alb_origin_name" {
  description = "ALB origin name"
  type        = string
}

variable "alb_origin_domain_name" {
  description = "ALB DNS name"
  type        = string
}

variable "acm_certificate_arn" {
  description = "ACM certificate ARN in us-east-1 for CloudFront"
  type        = string
}

variable "waf_web_acl_name" {
  description = "WAF Web ACL name"
  type        = string
}

variable "enable_managed_rules" {
  description = "Enable AWS managed WAF rules"
  type        = bool
  default     = true
}

variable "custom_header_name" {
  description = "Custom header name for origin request"
  type        = string
}

variable "custom_header_value" {
  description = "Custom header value for origin request"
  type        = string
}

variable "price_class" {
  description = "CloudFront Price Class"
  type        = string
  default     = "PriceClass_200"
}
