# variables declared inline in main.tf for the module example

variable "cluster_arn" {}
variable "cluster_name" {}
variable "service_name" {}
variable "desired_count" {}
variable "task_container_port" {}
variable "target_group_arn" {}
variable "key_name" {
  description = "Key pair name for EC2 instances"
  type        = string
  default     = "" # Make it optional with empty default
}
variable "instance_ami" {}
variable "instance_type" {}

variable "alb_allowed_cidrs" {
  type        = list(string)
  description = "CIDRs allowed to access ALB"
  default     = ["0.0.0.0/0"]
}

variable "common_tags" {
  type        = map(string)
  description = "Common tags applied to all resources"
  default     = {}
}


variable "project_name" {
  description = "Name prefix for all resources"
  type        = string
  default     = "ecs-preprod"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "preprod"
}

variable "ecs_instance_security_group_id" {
  description = "Security group ID for ECS instances"
  type        = string
}


variable "alb_security_group_id" {
  description = "Security group ID for ALB"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}



variable "public_subnet_ids" {
  description = "List of public subnet IDs"
  type        = list(string)
}
