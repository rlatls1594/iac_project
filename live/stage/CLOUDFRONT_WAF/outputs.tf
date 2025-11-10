output "cloudfront_domain_name" {
  value = module.cloudfront_waf.cloudfront_domain_name
}

output "cloudfront_id" {
  value = module.cloudfront_waf.cloudfront_distribution_id
}

output "waf_arn" {
  value = module.cloudfront_waf.waf_arn
}


# output "cloudfront_distribution_id" {
#   value = aws_cloudfront_distribution.main.id
# }

# output "cloudfront_domain_name" {
#   value = aws_cloudfront_distribution.main.domain_name
# }

# output "waf_arn" {
#   value = aws_wafv2_web_acl.cf_waf.arn
# }

# output "origin_request_policy_id" {
#   value = aws_cloudfront_origin_request_policy.custom_header_policy.id
# }
