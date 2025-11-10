variable "domain_name" {
  description = "Route53 hosted zone domain name"
  type        = string
}

variable "cloudfront_domain_name" {
  description = "CloudFront distribution domain name"
  type        = string
}

variable "root_acm_validation_name" {
  description = "Root domain ACM validation CNAME name"
  type        = string
}

variable "root_acm_validation_value" {
  description = "Root domain ACM validation CNAME value"
  type        = string
}

variable "www_acm_validation_name" {
  description = "www subdomain ACM validation CNAME name"
  type        = string
}

variable "www_acm_validation_value" {
  description = "www subdomain ACM validation CNAME value"
  type        = string
}

variable "account_id" {
  description = "AWS Account ID"
  type        = string
}

variable "acm_certificate_arn" {
  description = "ACM certificate ARN for CloudFront"
  type        = string
}




# variable "environment" {
#   description = "Deployment environment (e.g., stage, prod)"
#   type        = string
#   default     = "stage"
# }

# variable "account_id" {
#   description = "AWS Account ID"
#   type        = string
# }

# variable "domain_name" {
#   description = "Root domain for Route53 zone"
#   type        = string
#   default     = "withgod.click"
# }

# variable "root_alb_dns_name" {
#   description = "DNS name of root ALB"
#   type        = string
# }

# variable "root_alb_zone_id" {
#   description = "Zone ID of root ALB"
#   type        = string
# }

# variable "www_alb_dns_name" {
#   description = "DNS name of www ALB"
#   type        = string
# }

# variable "www_alb_zone_id" {
#   description = "Zone ID of www ALB"
#   type        = string
# }

# variable "root_acm_validation_name" {
#   description = "ACM validation CNAME name for root domain"
#   type        = string
# }

# variable "root_acm_validation_value" {
#   description = "ACM validation CNAME value for root domain"
#   type        = string
# }

# variable "www_acm_validation_name" {
#   description = "ACM validation CNAME name for www subdomain"
#   type        = string
# }

# variable "www_acm_validation_value" {
#   description = "ACM validation CNAME value for www subdomain"
#   type        = string
# }



# variable "environment" {
#   description = "stage dns"
#   type        = string
#   default     = "stage"
# }
