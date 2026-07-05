variable "project_name" {
  description = "Used to name OAC, header policy and distribution comment."
  type        = string
}

variable "aliases" {
  description = "List of alternate CNAMEs for the distribution (apex + www)."
  type        = list(string)
}

variable "origin_id" {
  description = "Logical id for the S3 origin in this distribution."
  type        = string
  default     = "s3-website-origin"
}

variable "s3_bucket_regional_domain_name" {
  description = "Regional domain name of the private S3 origin bucket."
  type        = string
}

variable "certificate_arn" {
  description = "ARN of the validated ACM certificate (us-east-1)."
  type        = string
}

variable "logs_bucket_domain_name" {
  description = "S3 logging bucket domain name. Pass empty string to disable logging (module still requires the attribute)."
  type        = string
  default     = ""
}

variable "content_security_policy" {
  description = "Content-Security-Policy header value to inject."
  type        = string
  default     = "default-src 'self'; img-src 'self' data:; script-src 'self'; style-src 'self' 'unsafe-inline'; font-src 'self' data:; connect-src 'self'; frame-ancestors 'none'; base-uri 'self'; form-action 'self'; object-src 'none'"
}

variable "tags" {
  description = "Tags applied to all resources in this module."
  type        = map(string)
  default     = {}
}