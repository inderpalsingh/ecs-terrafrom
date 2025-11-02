variable "vpc_id" {}
variable "subnet_ids" {
  type = list(string)
}
variable "security_groups" {
  type = list(string)
}

variable "load_balancer_name" {}
variable "load_balancer_internal" {}
variable "load_balancer_type" {}
variable "enable_deletion_protection" {}

variable "listener_port" {}
variable "listener_protocol" {}
variable "listener_rule_paths" {
  type    = list(string)
  default = ["/"]
}

variable "gateway_target_group_name" {}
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
