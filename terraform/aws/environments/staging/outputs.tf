output "alb_dns_name" {
  description = "DNS name of the load balancer"
  value       = module.alb.alb_dns_name
}

output "backend_ecs_cluster_id" {
  description = "ID of the backend ECS cluster"
  value       = module.ecs_backend.cluster_id
}

output "frontend_ecs_cluster_id" {
  description = "ID of the frontend ECS cluster"
  value       = module.ecs_frontend.cluster_id
}

output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "ecr_frontend_repository_url" {
  description = "URL of the frontend ECR repository"
  value       = module.ecr.frontend_repository_url
}

output "ecr_backend_repository_url" {
  description = "URL of the backend ECR repository"
  value       = module.ecr.backend_repository_url
}

output "backend_ecs_service_name" {
  description = "Name of the backend ECS service"
  value       = module.ecs_backend.service_name
}

output "frontend_ecs_service_name" {
  description = "Name of the frontend ECS service"
  value       = module.ecs_frontend.service_name
}
