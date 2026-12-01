variable "ecr_repo_name" {
  description = "ECR repository name."
  type        = string
}

variable "force_delete" {
  description = "Delete the repository even if it contains images."
  type        = bool
  default     = false
}
