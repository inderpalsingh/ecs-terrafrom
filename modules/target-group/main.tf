# Target Group + ALB + Listener + Listener Rule (path-based)


resource "aws_lb_target_group" "gateway_tg" {
  name        = var.gateway_target_group_name
  port        = var.target_group_port
  protocol    = var.target_group_protocol
  vpc_id      = aws_vpc.main.id
  target_type = var.target_group_target_type

  health_check {
    protocol            = var.health_check_protocol
    path                = var.health_check_path
    interval            = var.health_check_interval
    timeout             = var.health_check_timeout
    healthy_threshold   = var.health_check_healthy_threshold
    unhealthy_threshold = var.health_check_unhealthy_threshold
    matcher             = var.health_check_matcher
  }
}

resource "aws_lb" "gateway_alb" {
  name                       = var.load_balancer_name
  internal                   = var.load_balancer_internal
  load_balancer_type         = var.load_balancer_type
  security_groups            = var.security_groups
  subnets                    = var.subnet_ids
  enable_deletion_protection = var.enable_deletion_protection
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.gateway_alb.arn
  port              = var.listener_port
  protocol          = var.listener_protocol

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.gateway_tg.arn
  }
}

resource "aws_lb_listener_rule" "path_based_routing" {
  listener_arn = aws_lb_listener.http.arn
  priority     = 100

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.gateway_tg.arn
  }

  condition {
    path_pattern {
      values = var.listener_rule_paths
    }
  }
}
