output "distribution_id" {
  description = "ID of the CloudFront distribution (used by the CI invalidation step)."
  value       = aws_cloudfront_distribution.website.id
}

output "distribution_arn" {
  description = "ARN of the CloudFront distribution (used by the s3_origin bucket policy)."
  value       = aws_cloudfront_distribution.website.arn
}

output "distribution_domain_name" {
  description = "CloudFront-assigned domain name; used by the Route 53 alias record."
  value       = aws_cloudfront_distribution.website.domain_name
}

output "origin_access_control_id" {
  description = "ID of the OAC created for the S3 origin."
  value       = aws_cloudfront_origin_access_control.website.id
}