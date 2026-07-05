# Route 53 records module
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}
# Creates an A and AAAA alias record pointing the apex and the www subdomain
# at the CloudFront distribution. Alias (vs. CNAME) is free and supports apex.

data "aws_route53_zone" "primary" {
  name         = var.root_domain_name
  private_zone = false
}

resource "aws_route53_record" "apex_ipv4" {
  zone_id = data.aws_route53_zone.primary.zone_id
  name    = var.apex_record_name
  type    = "A"

  alias {
    name                   = var.cloudfront_domain_name
    zone_id                = "Z2FDTNDATAQYW2" # fixed CloudFront hosted zone id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "apex_ipv6" {
  zone_id = data.aws_route53_zone.primary.zone_id
  name    = var.apex_record_name
  type    = "AAAA"

  alias {
    name                   = var.cloudfront_domain_name
    zone_id                = "Z2FDTNDATAQYW2"
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "www_ipv4" {
  count   = var.enable_www ? 1 : 0
  zone_id = data.aws_route53_zone.primary.zone_id
  name    = "www.${var.root_domain_name}"
  type    = "A"

  alias {
    name                   = var.cloudfront_domain_name
    zone_id                = "Z2FDTNDATAQYW2"
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "www_ipv6" {
  count   = var.enable_www ? 1 : 0
  zone_id = data.aws_route53_zone.primary.zone_id
  name    = "www.${var.root_domain_name}"
  type    = "AAAA"

  alias {
    name                   = var.cloudfront_domain_name
    zone_id                = "Z2FDTNDATAQYW2"
    evaluate_target_health = false
  }
}