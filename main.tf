module "ecr" {
  source        = "./modules/ecr"
  ecr_repo_name = local.ecr_repo_name
}

module "codebuild" {
  source                  = "./modules/codebuild"
  project_name            = local.codebuild_project_name
  github_repo             = local.env.github_repo
  branch                  = local.env.branch
  ecr_repository          = module.ecr.repository_url
  codestar_connection_arn = var.codestar_connection_arn
}

module "ecs" {
  source             = "./modules/ecs"
  app_cluster_name   = local.app_cluster_name
  availability_zones = local.availability_zones

  app_task_family              = local.app_task_family
  app_task_name                = local.app_task_name
  ecr_repo_url                 = module.ecr.repository_url
  container_port               = local.env.container_port
  desired_count                = local.env.desired_count
  ecs_task_execution_role_name = local.ecs_task_execution_role_name

  application_load_balancer_name = local.application_load_balancer_name
  target_group_name              = local.target_group_name
  app_service_name               = local.app_service_name
}

module "codepipeline" {
  source                  = "./modules/codepipeline"
  pipeline_name           = local.pipeline_name
  codestar_connection_arn = var.codestar_connection_arn
  github_repository       = local.env.github_repo
  branch                  = local.env.branch
  codebuild_project_name  = module.codebuild.project_name
  ecs_cluster_name        = module.ecs.cluster_name
  ecs_service_name        = module.ecs.service_name
  artifact_bucket_prefix  = local.artifact_bucket_prefix
}
