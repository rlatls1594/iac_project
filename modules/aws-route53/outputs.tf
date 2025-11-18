output "zone_id" {
  value = aws_route53_zone.main.zone_id
}

output "zone_name" {
  value = aws_route53_zone.main.name
}

# output "cloudfront_domain_name" {
#   value = aws_cloudfront_distribution.main.domain_name
# }
