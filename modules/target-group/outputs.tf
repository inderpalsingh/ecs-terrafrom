output "gateway_tg_arn" {
  value = aws_lb_target_group.gateway_tg.arn
}

output "alb_dns_name" {
  value = aws_lb.gateway_alb.dns_name
}


output "ecs_instance_sg_id" {
  value = aws_security_group.ecs_instance_sg.id
}

output "alb_sg_id" {
  value = aws_security_group.alb_sg.id
}
