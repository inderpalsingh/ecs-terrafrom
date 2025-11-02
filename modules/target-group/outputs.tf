# output "gateway_tg_arn" {
#   value = aws_lb_target_group.gateway_tg.arn
# }

# output "alb_dns_name" {
#   value = aws_lb.gateway_alb.dns_name
# }


# output "ecs_instance_sg_id" {
#   value = aws_security_group.ecs_instance_sg.id
# }

# output "alb_sg_id" {
#   value = aws_security_group.alb_sg.id
# }



# Target Group outputs
output "gateway_tg_arn" {
  description = "ARN of the target group"
  value       = aws_lb_target_group.gateway_tg.arn
}

output "target_group_arn" {
  description = "ARN of the target group (alternative name)"
  value       = aws_lb_target_group.gateway_tg.arn
}

# ALB outputs
output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = aws_lb.gateway_alb.dns_name
}

output "alb_zone_id" {
  description = "Zone ID of the Application Load Balancer"
  value       = aws_lb.gateway_alb.zone_id
}

output "alb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = aws_lb.gateway_alb.arn
}

# Listener outputs
output "listener_arn" {
  description = "ARN of the ALB listener"
  value       = aws_lb_listener.http.arn
}

# Security group outputs (if needed)
output "alb_security_group_ids" {
  description = "Security group IDs associated with the ALB"
  value       = var.security_groups
}
