variable "root_domain_name" {
  description = "Root domain used to look up the existing Route 53 hosted zone (e.g. example.com)."
  type        = string
}

variable "apex_record_name" {
  description = "Name of the apex alias record (e.g. the campaign subdomain like campaign.example.com or just example.com)."
  type        = string
}

variable "cloudfront_domain_name" {
  description = "CloudFront distribution domain name returned by the cloudfront module."
  type        = string
}

variable "enable_www" {
  description = "If true, also create www.<root> alias records."
  type        = bool
  default     = true
}