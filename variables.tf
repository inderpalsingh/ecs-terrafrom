variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "cluster_name" {
  description = "ECS cluster name"
  type        = string
  default     = "ak-preprod-cluster"
}

variable "service_name" {
  description = "ECS service name"
  type        = string
  default     = "ak-preprod-gateway"
}

# variable "vpc_id" {
#   description = "Existing VPC id"
#   type        = string
# }


variable "environment" {
  description = "The environment name (e.g., dev, staging, prod)"
  type        = string
  default     = "preprod" # or whatever default you want
}
variable "subnet_ids" {
  description = "List of subnets for ALB and ECS instances"
  type        = list(string)
}

variable "alb_allowed_cidr" {
  description = "CIDR to allow inbound to ALB (HTTP/HTTPS)"
  type        = string
  default     = "0.0.0.0/0"
}

variable "alb_security_group_name" {
  description = "Name for ALB SG created in root"
  type        = string
  default     = "ecs-alb-sg"
}


variable "key_name" {
  description = "Key pair name for EC2 instances (existing)"
  type        = string
  default     = "ecs-pre-prod"
}

variable "instance_ami" {
  description = "AMI for ECS EC2 instances"
  type        = string
  default     = "ami-01fc890789da0c85a"
}

variable "instance_type" {
  description = "EC2 instance type for ECS instances"
  type        = string
  default     = "c6a.2xlarge"
}

# ALB/Target Group / Listener related
variable "alb_name" {
  type    = string
  default = "ecs-gateway-alb"
}

variable "target_group_name" {
  type    = string
  default = "ak-preprod-gateway"
}

variable "target_group_port" {
  type    = number
  default = 5555
}

variable "target_group_protocol" {
  type    = string
  default = "HTTP"
}

variable "listener_port" {
  type    = number
  default = 80
}

variable "listener_protocol" {
  type    = string
  default = "HTTP"
}

variable "listener_rule_paths" {
  type    = list(string)
  default = ["/gateway-service/*"]
}

variable "desired_count" {
  type    = number
  default = 2
}
