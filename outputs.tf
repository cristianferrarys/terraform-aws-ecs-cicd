output "ecr_repository_url" {
  description = "Push application images here."
  value       = module.ecr.repository_url
}

output "app_url" {
  description = "Public URL of the application (HTTP)."
  value       = "http://${module.ecs.alb_dns_name}"
}

output "pipeline_name" {
  description = "CodePipeline that builds and deploys the application."
  value       = module.codepipeline.pipeline_name
}
