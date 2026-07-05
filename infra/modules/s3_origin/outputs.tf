output "bucket_id" {
  description = "Name (id) of the S3 website bucket."
  value       = aws_s3_bucket.website.id
}

output "bucket_arn" {
  description = "ARN of the S3 website bucket."
  value       = aws_s3_bucket.website.arn
}

output "bucket_regional_domain_name" {
  description = "Regional domain name of the bucket; used as the CloudFront origin."
  value       = aws_s3_bucket.website.bucket_regional_domain_name
}