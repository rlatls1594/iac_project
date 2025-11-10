provider "aws" {
  alias  = "global"
  region = "us-east-1"
}

# ------------------------------------------------------------
# WAF (CloudFront Scope)
# ------------------------------------------------------------
resource "aws_wafv2_web_acl" "cf_waf" {
  provider = aws.global
  name  = var.waf_web_acl_name
  scope = "CLOUDFRONT"

  default_action {
    allow {}
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = var.waf_web_acl_name
    sampled_requests_enabled   = true
  }

  dynamic "rule" {
    for_each = var.enable_managed_rules ? [
      { name = "AWSCommonRuleSet", group = "AWSManagedRulesCommonRuleSet", prio = 1 },
      { name = "KnownBadInputs", group = "AWSManagedRulesKnownBadInputsRuleSet", prio = 2 },
      { name = "IPReputation", group = "AWSManagedRulesAmazonIpReputationList", prio = 3 }
    ] : []

    content {
      name     = rule.value.name
      priority = rule.value.prio

      statement {
        managed_rule_group_statement {
          name        = rule.value.group
          vendor_name = "AWS"
        }
      }

      override_action {
        none {}
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = rule.value.name
        sampled_requests_enabled   = true
      }
    }
  }

  # Always-on custom SQLi rule
  rule {
    name     = "BlockSQLi"
    priority = 100

    statement {
      sqli_match_statement {
        field_to_match {
          all_query_arguments {}
        }

        text_transformation {
          priority = 0
          type     = "URL_DECODE"
        }

        text_transformation {
          priority = 1
          type     = "LOWERCASE"
        }
      }
    }

    action {
      block {}
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "BlockSQLi"
      sampled_requests_enabled   = true
    }
  }
}

# ------------------------------------------------------------
# CloudFront Origin Request Policy
# ------------------------------------------------------------
# resource "aws_cloudfront_origin_request_policy" "custom_header_policy" {
#   name = "Add-Custom-Origin-Access-Header-and-Host"

#   headers_config {
#     header_behavior = "whitelist"
#     headers { items = ["Host", "X-Custom-Origin-Access"] } # 'Host'와 보안 헤더 명시
#     # headers { items = [var.custom_header_name, "Host"] }
#   }

# 위에 삑 나서 Host 헤더를 그대로 전달하도록 다시 설정
resource "aws_cloudfront_origin_request_policy" "host_forward" {
  name = "forward-host-header"
  
  headers_config {
    header_behavior = "whitelist"
    headers {
      items = ["Host"]
    }
  }

  query_strings_config { query_string_behavior = "none" }
  cookies_config { cookie_behavior = "none" }
}

# ------------------------------------------------------------
# CloudFront Distribution
# ------------------------------------------------------------
resource "aws_cloudfront_distribution" "main" {
  provider = aws.global

  origin {
    domain_name = data.aws_lb.helm_alb.dns_name
    origin_id   = "helm-alb-origin"

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "https-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }

    # custom_header {
    #   name  = "Host"
    #   value = "withgod.click"
    # }

    # custom_header {
    #   name  = var.custom_header_name # 예: "X-Custom-Origin-Access"
    #   value = var.custom_header_value # 예: "true"
    # }
  }

  enabled             = true
  is_ipv6_enabled     = true
  default_root_object = "index.html"
  price_class         = var.price_class

  # --------------------------------------------------------
  # default_cache_behavior: Cache Policy + Origin Request Policy
  # --------------------------------------------------------
  default_cache_behavior {
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    target_origin_id       = "helm-alb-origin"
    viewer_protocol_policy = "redirect-to-https"

    # Managed Cache Policy 사용
    cache_policy_id = data.aws_cloudfront_cache_policy.managed_optimized.id

    # Custom Header용 Origin Request Policy 연결
    origin_request_policy_id = aws_cloudfront_origin_request_policy.host_forward.id
  }

  restrictions {
    geo_restriction { restriction_type = "none" }
  }

  aliases = ["withgod.click", "www.withgod.click"]

  viewer_certificate {
    acm_certificate_arn      = var.acm_certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }

  web_acl_id = aws_wafv2_web_acl.cf_waf.arn
}

# ------------------------------------------------------------
# Data source: Managed Cache Policy 가져오기
# ------------------------------------------------------------
data "aws_cloudfront_cache_policy" "managed_optimized" {
  name = "Managed-CachingOptimized"
}
