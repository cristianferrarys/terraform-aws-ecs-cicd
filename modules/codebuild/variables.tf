variable "project_name" {
  description = "CodeBuild project name."
  type        = string
}

variable "github_repo" {
  description = "GitHub repository in owner/name format."
  type        = string
}

variable "branch" {
  description = "Branch to build."
  type        = string
  default     = "main"
}

variable "ecr_repository" {
  description = "ECR repository URL where the image is pushed."
  type        = string
}

variable "codestar_connection_arn" {
  description = "ARN of the CodeStar/CodeConnections connection to GitHub."
  type        = string
}

variable "buildspec_file" {
  description = "Path to the buildspec file inside the application repository."
  type        = string
  default     = "buildspec.yml"
}

variable "compute_type" {
  description = "CodeBuild compute type."
  type        = string
  default     = "BUILD_GENERAL1_SMALL"
}

variable "build_image" {
  description = "CodeBuild managed image."
  type        = string
  default     = "aws/codebuild/standard:7.0"
}
