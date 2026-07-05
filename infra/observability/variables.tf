variable "project_name" {
  description = "Used as a prefix for alarm / topic names."
  type        = string
}

variable "distribution_id" {
  description = "CloudFront distribution id the alarms watch."
  type        = string
}

variable "logs_bucket_name" {
  description = "S3 logs bucket name. Reserved for a future real-time log pipeline; not currently wired."
  type        = string
  default     = ""
}

variable "alert_email" {
  description = "Email to subscribe to the alerts SNS topic. Empty string = no subscription (topic still created)."
  type        = string
  default     = ""
}