# CloudFront distribution module
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}
# A private S3 origin exposed globally via https only, with a hardened response
# headers policy, gzip/Brotli compression, and OAC instead of the legacy OAI.

# Origin Access Control — modern replacement for Origin Access Identity.
resource "aws_cloudfront_origin_access_control" "website" {
  name                              = "${var.project_name}-oac"
  description                       = "OAC for ${var.project_name} S3 origin"
  origin_access_control_origin_type = "s3"
  signing_protocol                  = "sigv4"
  signing_behavior                  = "always"
}

# A response headers policy that hardens the site.
resource "aws_cloudfront_response_headers_policy" "security" {
  name    = "${var.project_name}-security-headers"
  comment = "Strict security headers for ${var.project_name}"

  security_headers_config {
    strict_transport_security {
      access_control_max_age_sec = 63072000 # 2 years
      include_subdomains         = true
      preload                    = true
      override                   = true
    }

    content_type_options {
      override = true
    }

    frame_options {
      frame_option = "DENY"
      override     = true
    }

    referrer_policy {
      referrer_policy = "strict-origin-when-cross-origin"
      override        = true
    }

    content_security_policy {
      content_security_policy = var.content_security_policy
      override                = true
    }
  }
}

resource "aws_cloudfront_distribution" "website" {
  enabled             = true
  is_ipv6_enabled     = true
  comment             = "${var.project_name} distribution"
  default_root_object = "index.html"

  # PriceClass_All uses every edge POP — required to hit the global TTFB targets.
  price_class = "PriceClass_All"

  aliases = var.aliases

  origin {
    domain_name              = var.s3_bucket_regional_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.website.id
    origin_id                = var.origin_id
  }

  default_cache_behavior {
    target_origin_id       = var.origin_id
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true

    # AWS-managed policy: cache based only on the origin object, ignore most
    # query strings/headers, long TTL, but still respects origin Cache-Control.
    cache_policy_id = "658327ea-f89d-4fab-a63d-7e88639e58f6" # CachingOptimized

    # CORS-S3Origin: forward the Origin header so S3 can answer CORS preflight.
    origin_request_policy_id = "88a4eaf9-87b1-4f7c-8377-c8a0a4a56f89" # CORS-S3Origin

    response_headers_policy_id = aws_cloudfront_response_headers_policy.security.id
  }

  # S3 doesn't support HTTP→HTTPS at the origin itself, but CloudFront always
  # talks to S3 over HTTPS by default for OAC origins; we expose a knob for tests.
  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn      = var.certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }

  # Show a friendly 404 page instead of the default XML error from S3.
  custom_error_response {
    error_code            = 404
    response_page_path    = "/error.html"
    response_code         = 404
    error_caching_min_ttl = 60
  }

  custom_error_response {
    error_code            = 403
    response_page_path    = "/error.html"
    response_code         = 404
    error_caching_min_ttl = 60
  }

  # Standard logging — written to a (optional) logs bucket passed from the root.
  logging_config {
    include_cookies = false
    bucket          = var.logs_bucket_domain_name
    prefix          = "cloudfront/"
  }

  tags = var.tags

  # ACM cert must be validated before the distribution references it.
  # OAC is created in this module; bucket policy (in s3_origin) depends on
  # this distribution's ARN. Terraform handles the cycle cleanly via data flow.
  depends_on = [aws_cloudfront_origin_access_control.website]
}