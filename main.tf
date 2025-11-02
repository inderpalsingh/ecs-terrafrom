# Root module - wires together VPC (existing), ALB/TargetGroup module and ECS module
# Create a new key pair
resource "tls_private_key" "ecs_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "ecs_preprod" {
  key_name   = "ecs-pre-prod"
  public_key = tls_private_key.ecs_key.public_key_openssh
}

# Save the private key to a file (optional)
resource "local_file" "private_key" {
  content         = tls_private_key.ecs_key.private_key_pem
  filename        = "ecs-pre-prod.pem"
  file_permission = "0400"
}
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
  # NO vpc_id parameter here - the module CREATES the VPC
}


# Create an ALB security group (root) and pass to module
resource "aws_security_group" "ecs_instance_sg" {
  name        = "ecs-instance-sg-${var.environment}"
  description = "Security group for ECS instances"
  vpc_id      = module.vpc.vpc_id

  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  ingress {
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "ecs-instance-sg-${var.environment}"
    Environment = var.environment
  }
}

resource "aws_security_group" "alb_sg" {
  name        = "alb-sg-${var.environment}"
  description = "Security group for ALB"
  vpc_id      = module.vpc.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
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
    Name        = "alb-sg-${var.environment}"
    Environment = var.environment
  }
}
module "target_group" {
  source = "./modules/target-group"

  vpc_id              = module.vpc.vpc_id
  subnet_ids          = module.vpc.public_subnet_ids
  security_groups     = [aws_security_group.alb_sg.id]
  listener_port       = var.listener_port
  listener_protocol   = var.listener_protocol
  listener_rule_paths = var.listener_rule_paths

  # gateway_target_group_name = var.target_group_name
  target_group_port        = var.target_group_port
  target_group_protocol    = var.target_group_protocol
  target_group_target_type = "instance"

  # Other variables your module likely needs (check your variables.tf)
  gateway_target_group_name  = "ecs-tg-${var.environment}"
  load_balancer_name         = "ecs-alb-${var.environment}"
  environment                = var.environment
  load_balancer_internal     = false
  load_balancer_type         = "application"
  enable_deletion_protection = false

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
  target_group_arn               = module.target_group.gateway_tg_arn
  key_name                       = aws_key_pair.ecs_preprod.key_name
  instance_ami                   = var.instance_ami
  instance_type                  = var.instance_type
  alb_security_group_id          = aws_security_group.alb_sg.id
  ecs_instance_security_group_id = aws_security_group.ecs_instance_sg.id
  vpc_id                         = module.vpc.vpc_id
  public_subnet_ids              = module.vpc.public_subnet_ids


}
