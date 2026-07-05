# ACM certificate module
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}
# CloudFront REQUIRES the certificate to live in us-east-1; provider aliases
# are set up in the root main.tf so this module works from any deployment region.

resource "aws_acm_certificate" "cert" {
  domain_name               = var.domain_name
  subject_alternative_names = var.subject_alternative_names
  validation_method         = "DNS"

  # Force a new cert when the domain set changes (cleaner than mutating).
  lifecycle {
    create_before_destroy = true
  }

  tags = var.tags
}

# Look up the hosted zone so we can create the validation records.
data "aws_route53_zone" "primary" {
  name         = var.root_domain_name
  private_zone = false
}

# Create one validation record per domain (subject + alternates).
resource "aws_route53_record" "validation" {
  for_each = {
    for dvo in aws_acm_certificate.cert.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  allow_overwrite = true
  zone_id         = data.aws_route53_zone.primary.zone_id
  name            = each.value.name
  type            = each.value.type
  records         = [each.value.record]
  ttl             = 60
}

# Wait until ACM confirms validation. This makes downstream resources
# (CloudFront viewer_certificate) safe to reference the cert arn immediately.
resource "aws_acm_certificate_validation" "cert" {
  certificate_arn         = aws_acm_certificate.cert.arn
  validation_record_fqdns = [for r in aws_route53_record.validation : r.fqdn]
}