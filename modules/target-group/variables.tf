variable "vpc_id" {}
variable "subnet_ids" {
  type = list(string)
}
variable "security_groups" {
  type = list(string)
}

variable "load_balancer_name" {
  description = "Name of the load balancer"
  type        = string
}
variable "load_balancer_internal" {
  description = "Whether the load balancer is internal"
  type        = bool
  default     = false
}
variable "load_balancer_type" {
  description = "Type of load balancer"
  type        = string
  default     = "application"
}

variable "enable_deletion_protection" {
  description = "Enable deletion protection"
  type        = bool
  default     = false
}

variable "listener_port" {}
variable "listener_protocol" {}
variable "listener_rule_paths" {
  type    = list(string)
  default = ["/"]
}

variable "environment" {
  description = "Environment name"
  type        = string
}
variable "gateway_target_group_name" {
  description = "Name of the target group"
  type        = string
}
variable "target_group_port" {}
variable "target_group_protocol" {}
variable "target_group_target_type" {}

variable "health_check_protocol" {}
variable "health_check_path" {}
variable "health_check_interval" {}
variable "health_check_timeout" {}
variable "health_check_healthy_threshold" {}
variable "health_check_unhealthy_threshold" {}
variable "health_check_matcher" {}
