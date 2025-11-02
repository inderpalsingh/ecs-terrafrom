# output "alb_sg_id" {
#   description = "ALB security group ID"
#   value       = aws_security_group.alb_sg.id
# }

# output "ecs_instance_sg_id" {
#   description = "ECS instance security group ID"
#   value       = aws_security_group.ecs_instance_sg.id
# }


output "service_name" {
  value = aws_ecs_service.service.name
}

output "task_definition_arn" {
  value = aws_ecs_task_definition.task.arn
}
