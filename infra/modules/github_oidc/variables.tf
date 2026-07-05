variable "project_name" {
  description = "Used as a prefix for IAM role / policy names."
  type        = string
}

variable "github_repo" {
  description = "<owner>/<repo> of the GitHub repo that is allowed to assume the role (e.g. diego/campaign-landing-page)."
  type        = string
}

variable "github_branch" {
  description = "Branch allowed to assume the role (default main)."
  type        = string
  default     = "main"
}

variable "s3_bucket_arn" {
  description = "ARN of the S3 bucket the deployer can write to."
  type        = string
}

variable "cloudfront_distribution_arn" {
  description = "ARN of the CloudFront distribution the deployer can invalidate."
  type        = string
}

variable "tags" {
  description = "Tags applied to all resources in this module."
  type        = map(string)
  default     = {}
}