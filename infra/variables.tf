###############
# Top-level   #
###############
variable "project_name" {
  description = "Used as a prefix for IAM role / OAC / policy names."
  type        = string
  default     = "campaign-landing-page"
}

variable "aws_region" {
  description = "Region for S3 + CloudFront + IAM. Defaults to us-east-1 so a single provider works; change freely, the cert always lives in us-east-1."
  type        = string
  default     = "us-east-1"
}

variable "github_repo" {
  description = "<owner>/<repo> allowed to assume the deployer role via OIDC."
  type        = string
  default     = "diego/aws-portfolio-landing-page"
}

variable "github_branch" {
  description = "Branch allowed to assume the deployer role via OIDC."
  type        = string
  default     = "main"
}

variable "tags" {
  description = "Extra tags applied on top of the provider default_tags."
  type        = map(string)
  default     = {}
}

###############
# Domain      #
###############
variable "root_domain_name" {
  description = "Existing Route 53 hosted zone root (e.g. example.com)."
  type        = string
}

variable "apex_record_name" {
  description = "DNS name of the campaign apex record (e.g. campaign.example.com or example.com)."
  type        = string
}

variable "enable_www_alias" {
  description = "If true, also serve www.<root> via CloudFront."
  type        = bool
  default     = true
}

variable "subject_alternative_names" {
  description = "SANs to include on the ACM cert."
  type        = list(string)
  default     = []
}

###############
# S3          #
###############
variable "bucket_name" {
  description = "Globally unique S3 bucket name for the website origin."
  type        = string
}

variable "logs_bucket_name" {
  description = "Optional S3 bucket for CloudFront access logs. If empty, logging is skipped and a small logs bucket is created."
  type        = string
  default     = ""
}

variable "force_destroy_bucket" {
  description = "Allow the bucket to be destroyed when running `terraform destroy` even if it has objects. Handy for a portfolio/scratch stack."
  type        = bool
  default     = true
}

variable "alert_email" {
  description = "Email address to receive CloudWatch alarm notifications. Leave empty to skip creating the SNS topic / alarms."
  type        = string
  default     = ""
}