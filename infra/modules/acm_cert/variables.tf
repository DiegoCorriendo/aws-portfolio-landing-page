variable "domain_name" {
  description = "Primary domain (apex or www). Becomes the cert's CN."
  type        = string
}

variable "subject_alternative_names" {
  description = "SANs to include on the cert (e.g. www subdomain)."
  type        = list(string)
  default     = []
}

variable "root_domain_name" {
  description = "Root domain used to look up the existing Route 53 hosted zone (e.g. example.com)."
  type        = string
}

variable "tags" {
  description = "Tags applied to all resources in this module."
  type        = map(string)
  default     = {}
}