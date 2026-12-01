locals {
  env_name = terraform.workspace
  env      = var.environments[local.env_name]

  availability_zones = ["${var.region}a", "${var.region}b", "${var.region}c"]

  # Naming convention: every resource is prefixed with the workspace name.
  ecr_repo_name                  = local.env_name
  codebuild_project_name         = "${local.env_name}-cb"
  app_cluster_name               = "${local.env_name}-cluster"
  app_task_family                = "${local.env_name}-task"
  app_task_name                  = "${local.env_name}-task"
  ecs_task_execution_role_name   = "${local.env_name}-task-execution-role"
  application_load_balancer_name = "${local.env_name}-alb"
  target_group_name              = "${local.env_name}-alb-tg"
  app_service_name               = "${local.env_name}-service"
  pipeline_name                  = "${local.env_name}-pipeline"
  artifact_bucket_prefix         = "${local.env_name}-pipeline-artifacts"
}
