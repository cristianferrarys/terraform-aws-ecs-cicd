variable "pipeline_name" {
  description = "CodePipeline name."
  type        = string
}

variable "codestar_connection_arn" {
  description = "ARN of the CodeStar/CodeConnections connection to GitHub."
  type        = string
}

variable "github_repository" {
  description = "GitHub repository in owner/name format."
  type        = string
}

variable "branch" {
  description = "Branch that triggers the pipeline."
  type        = string
  default     = "main"
}

variable "codebuild_project_name" {
  description = "CodeBuild project used in the Build stage."
  type        = string
}

variable "ecs_cluster_name" {
  description = "Target ECS cluster."
  type        = string
}

variable "ecs_service_name" {
  description = "Target ECS service."
  type        = string
}

variable "artifact_bucket_prefix" {
  description = "Prefix for the S3 artifact bucket (a random suffix is appended)."
  type        = string
}
