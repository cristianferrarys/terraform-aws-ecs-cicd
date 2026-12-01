variable "app_cluster_name" {
  description = "ECS cluster name."
  type        = string
}

variable "availability_zones" {
  description = "Availability zones whose default subnets are used by the ALB and the service."
  type        = list(string)
}

variable "app_task_family" {
  description = "ECS task definition family."
  type        = string
}

variable "app_task_name" {
  description = "Container name inside the task definition."
  type        = string
}

variable "ecr_repo_url" {
  description = "ECR repository URL of the application image."
  type        = string
}

variable "container_port" {
  description = "Port exposed by the application container."
  type        = number
}

variable "task_cpu" {
  description = "Fargate task CPU units."
  type        = number
  default     = 256
}

variable "task_memory" {
  description = "Fargate task memory (MiB)."
  type        = number
  default     = 512
}

variable "desired_count" {
  description = "Number of running tasks."
  type        = number
  default     = 1
}

variable "ecs_task_execution_role_name" {
  description = "ECS task execution role name."
  type        = string
}

variable "application_load_balancer_name" {
  description = "ALB name."
  type        = string
}

variable "target_group_name" {
  description = "ALB target group name."
  type        = string
}

variable "health_check_path" {
  description = "HTTP path used by the target group health check."
  type        = string
  default     = "/"
}

variable "app_service_name" {
  description = "ECS service name."
  type        = string
}
