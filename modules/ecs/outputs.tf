output "cluster_name" {
  description = "ECS cluster name."
  value       = aws_ecs_cluster.app_cluster.name
}

output "service_name" {
  description = "ECS service name."
  value       = aws_ecs_service.app_service.name
}

output "alb_dns_name" {
  description = "Public DNS name of the ALB."
  value       = aws_alb.application_load_balancer.dns_name
}
