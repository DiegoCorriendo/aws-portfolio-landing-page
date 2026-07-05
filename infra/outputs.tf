output "website_url" {
  description = "Public HTTPS URL of the landing page."
  value       = "https://${var.apex_record_name}"
}

output "s3_bucket_name" {
  description = "Name of the S3 origin bucket (used by the CI sync step)."
  value       = module.s3_origin.bucket_id
}

output "cloudfront_distribution_id" {
  description = "ID of the CloudFront distribution (used by the CI invalidation step)."
  value       = module.cloudfront.distribution_id
}

output "cloudfront_domain_name" {
  description = "CloudFront-assigned domain name."
  value       = module.cloudfront.distribution_domain_name
}

output "github_actions_role_arn" {
  description = "ARN GitHub Actions should assume via OIDC. Put this in your workflow's role-to-assume field."
  value       = module.github_oidc.role_arn
}

output "acm_certificate_arn" {
  description = "ARN of the validated ACM certificate."
  value       = module.acm_cert.certificate_arn
}