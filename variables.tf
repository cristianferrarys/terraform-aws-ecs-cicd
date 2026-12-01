variable "region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "us-west-2"
}

variable "aws_profile" {
  description = "AWS CLI profile. Leave null to use environment credentials."
  type        = string
  default     = null
}

variable "codestar_connection_arn" {
  description = "ARN of an existing (already authorized) CodeStar/CodeConnections connection to GitHub."
  type        = string
}

variable "environments" {
  description = "Per-workspace settings. The key must match the Terraform workspace name."
  type = map(object({
    github_repo    = string # owner/name of the application repository
    branch         = optional(string, "main")
    container_port = optional(number, 8000)
    desired_count  = optional(number, 1)
  }))
}
