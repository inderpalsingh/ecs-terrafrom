# ECS service (EC2 launch type) + task definition + ECS instance autoscaling/launch config (lightweight)


# Minimal task definition
resource "aws_ecs_task_definition" "task" {
  family                   = "${var.service_name}-task"
  network_mode             = "bridge"
  requires_compatibilities = ["EC2"]
  container_definitions = jsonencode([{
    name      = var.service_name
    image     = "nginx:stable"
    cpu       = 256
    memory    = 512
    essential = true
    portMappings = [
      {
        containerPort = var.task_container_port
        hostPort      = var.task_container_port
        protocol      = "tcp"
      }
    ]
  }])
}

# Create ECS service role so ECS can validate target group and manage service
resource "aws_iam_role" "ecs_service_role" {
  name = "${var.service_name}-ecs-service-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ecs.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}


resource "aws_instance" "ecs_instance" {
  ami                         = var.instance_ami
  instance_type               = var.instance_type
  key_name                    = var.key_name
  subnet_id                   = module.vpc.public_subnet_ids
  associate_public_ip_address = true

  # THE SECURITY GROUP
  vpc_security_group_ids = [var.ecs_instance_security_group_id]

  tags = {
    Name = "${var.project_name}-${var.environment}-ecs-instance"
  }
}

resource "aws_iam_role_policy_attachment" "ecs_service_role_attach" {
  role       = aws_iam_role.ecs_service_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEC2ContainerServiceRole"
}

resource "aws_ecs_service" "service" {
  name            = var.service_name
  cluster         = var.cluster_arn
  task_definition = aws_ecs_task_definition.task.arn
  desired_count   = var.desired_count
  launch_type     = "EC2"

  load_balancer {
    target_group_arn = var.target_group_arn
    container_name   = var.service_name
    container_port   = var.task_container_port
  }

  deployment_minimum_healthy_percent = 50
  deployment_maximum_percent         = 200

}
