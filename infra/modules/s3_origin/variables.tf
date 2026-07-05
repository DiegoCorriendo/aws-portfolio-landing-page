variable "bucket_name" {
  description = "Globally unique name of the S3 bucket that hosts the static assets."
  type        = string
}

variable "cloudfront_distribution_arn" {
  description = "ARN of the CloudFront distribution allowed to read from this bucket via OAC."
  type        = string
}

variable "force_destroy" {
  description = "If true, the bucket can be deleted even when it contains objects."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to all resources in this module."
  type        = map(string)
  default     = {}
}