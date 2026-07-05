# Composes the four infrastructure modules. Reads like a topology sketch:
#   acm_cert  → cloudfront  → s3_origin
#                       ↓ provides distribution ARN
#                   github_oidc  (least-privilege deployer role)
#   route53 → points at cloudfront
#
# The S3 bucket policy needs CloudFront's distribution ARN, and CloudFront needs
# the bucket's regional domain name. We break the cycle by creating the
# CloudFront distribution first (referencing the bucket domain name) and THEN
# writing the bucket policy that authorizes that distribution arn. The s3_origin
# module exposes a (bucket_regional_domain_name) output we use here, and
# internally waits on the bucket policy resource.

locals {
  aliases = compact([var.apex_record_name, var.enable_www_alias ? "www.${var.root_domain_name}" : ""])
  sans    = compact(concat(var.subject_alternative_names, var.enable_www_alias ? ["www.${var.root_domain_name}"] : []))
}

###############
# Logging bucket (optional, lightweight, private)
###############
resource "aws_s3_bucket" "logs" {
  bucket = var.logs_bucket_name != "" ? var.logs_bucket_name : "${var.bucket_name}-logs"
  tags   = var.tags
}

resource "aws_s3_bucket_ownership_controls" "logs" {
  bucket = aws_s3_bucket.logs.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "logs" {
  bucket                  = aws_s3_bucket.logs.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_acl" "logs" {
  depends_on = [aws_s3_bucket_ownership_controls.logs]
  bucket     = aws_s3_bucket.logs.id
  acl        = "log-delivery-write"
}

###############
# S3 origin — first, so CloudFront has a domain name to point at.
# (Its bucket policy is created internally and depends on cloudfront_distribution_arn below.)
###############
module "s3_origin" {
  source = "./modules/s3_origin"

  bucket_name                 = var.bucket_name
  force_destroy               = var.force_destroy_bucket
  cloudfront_distribution_arn = module.cloudfront.distribution_arn
  tags                        = var.tags
}

###############
# ACM cert — provision in us-east-1 (CloudFront hard requirement).
###############
module "acm_cert" {
  source = "./modules/acm_cert"

  providers = {
    aws = aws.us_east_1
  }

  domain_name               = var.apex_record_name
  subject_alternative_names = local.sans
  root_domain_name          = var.root_domain_name
  tags                      = var.tags
}

###############
# CloudFront distribution
###############
module "cloudfront" {
  source = "./modules/cloudfront"

  project_name                   = var.project_name
  aliases                        = local.aliases
  origin_id                      = "s3-website-origin"
  s3_bucket_regional_domain_name = module.s3_origin.bucket_regional_domain_name
  certificate_arn                = module.acm_cert.certificate_arn
  logs_bucket_domain_name        = aws_s3_bucket.logs.bucket_domain_name
  tags                           = var.tags
}

###############
# Route 53 alias records → CloudFront
###############
module "route53" {
  source = "./modules/route53"

  root_domain_name       = var.root_domain_name
  apex_record_name       = var.apex_record_name
  cloudfront_domain_name = module.cloudfront.distribution_domain_name
  enable_www             = var.enable_www_alias
}

###############
# GitHub OIDC deployer role — least privilege IAM for CI
###############
module "github_oidc" {
  source = "./modules/github_oidc"

  project_name                = var.project_name
  github_repo                 = var.github_repo
  github_branch               = var.github_branch
  s3_bucket_arn               = module.s3_origin.bucket_arn
  cloudfront_distribution_arn = module.cloudfront.distribution_arn
  tags                        = var.tags
}

###############
# Observability — CloudFront real-time log config + CloudWatch alarms
###############
module "observability" {
  source = "./observability"

  project_name     = var.project_name
  distribution_id  = module.cloudfront.distribution_id
  logs_bucket_name = aws_s3_bucket.logs.id
  alert_email      = var.alert_email
}