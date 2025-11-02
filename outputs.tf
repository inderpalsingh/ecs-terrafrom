output "target_group_arn" {
  value = module.target_group.gateway_tg_arn
}

output "ecs_cluster_arn" {
  value = aws_ecs_cluster.cluster.arn
}

output "ecs_service_name" {
  value = module.ecs_services.service_name
}


output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = module.target_group.alb_dns_name
}
