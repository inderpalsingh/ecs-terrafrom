# Root module - wires together VPC (existing), ALB/TargetGroup module and ECS module

resource "aws_ecs_cluster" "cluster" {
  name = var.cluster_name
}

module "vpc" {
  source             = "./modules/vpc"
  vpc_name           = var.cluster_name
  aws_region         = var.aws_region
  vpc_cidr           = "10.0.0.0/16"
  subnet_cidrs       = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  subnet_tags_prefix = "ecs-public-"
}


# Create an ALB security group (root) and pass to module
resource "aws_security_group" "alb_sg" {
  name        = "ecs-preprod-alb-sg"
  description = "Security group for ALB (HTTP/HTTPS)"
  vpc_id      = module.vpc.vpc_id

  ingress {
    description = "Allow HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "ecs-preprod-alb-sg"
    Environment = "preprod"
  }
}

module "target_group" {
  source = "./modules/target-group"

  vpc_id                     = module.vpc.vpc_id
  subnet_ids                 = module.vpc.public_subnet_ids
  security_groups            = [aws_security_group.alb_sg.id]
  load_balancer_name         = var.alb_name
  load_balancer_internal     = false
  load_balancer_type         = "application"
  enable_deletion_protection = false
  listener_port              = var.listener_port
  listener_protocol          = var.listener_protocol
  listener_rule_paths        = var.listener_rule_paths

  gateway_target_group_name = var.target_group_name
  target_group_port         = var.target_group_port
  target_group_protocol     = var.target_group_protocol
  target_group_target_type  = "instance"

  health_check_protocol            = "HTTP"
  health_check_path                = "/gateway-service/health"
  health_check_interval            = 30
  health_check_timeout             = 5
  health_check_healthy_threshold   = 5
  health_check_unhealthy_threshold = 2
  health_check_matcher             = "200"

}

module "ecs_services" {
  source = "./modules/ecs-service"

  cluster_arn                    = aws_ecs_cluster.cluster.arn
  cluster_name                   = aws_ecs_cluster.cluster.name
  service_name                   = var.service_name
  desired_count                  = var.desired_count
  task_container_port            = var.target_group_port
  ecs_instance_security_group_id = aws_security_group.ecs_instance_sg.id
  target_group_arn               = module.target_group.gateway_tg_arn
  key_name                       = var.key_name
  instance_ami                   = var.instance_ami
  instance_type                  = var.instance_type

  alb_security_group_id = aws_security_group.alb_sg.id


  vpc_id = module.vpc.vpc_id

}
