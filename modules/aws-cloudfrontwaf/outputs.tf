output "cloudfront_distribution_id" {
  value = aws_cloudfront_distribution.main.id
}

output "cloudfront_domain_name" {
  value = aws_cloudfront_distribution.main.domain_name
}

output "waf_arn" {
  value = aws_wafv2_web_acl.cf_waf.arn
}

output "origin_request_policy_id" {
  value = aws_cloudfront_origin_request_policy.host_forward.id
}


# output "cloudfront_domain_name" {
#   description = "CloudFront distribution domain name"
#   value       = aws_cloudfront_distribution.main.domain_name
# }

# output "waf_arn" {
#   description = "WAF Web ACL ARN"
#   value       = aws_wafv2_web_acl.main.arn
# }

# output "alb_dns" {
#   description = "ALB DNS name (origin)"
#   value       = data.aws_lb.helm_alb.dns_name
# }

# output "cloudfront_id" {
#   value = aws_cloudfront_distribution.main.id
# }
