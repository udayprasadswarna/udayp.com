variable "domain" {
  description = "Root domain for the site"
  type        = string
  default     = "udayp.com"
}

variable "region" {
  description = "AWS region for the S3 bucket"
  type        = string
  default     = "us-east-2"
}

variable "github_repo" {
  description = "GitHub repo allowed to deploy, as owner/name (e.g. udayp/udayp.com)"
  type        = string
}

variable "create_github_oidc_provider" {
  description = "Set false if your AWS account already has the GitHub OIDC provider"
  type        = bool
  default     = true
}
