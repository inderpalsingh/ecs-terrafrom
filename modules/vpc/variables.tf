variable "vpc_name" {
  description = "Name of the VPC"
  type        = string
  default     = "main-vpc"
}

variable "aws_region" {
  description = "AWS region for deployment"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidrs" {
  description = "List of CIDRs for the public subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
}

variable "subnet_tags_prefix" {
  description = "Prefix for subnet name tags"
  type        = string
  default     = "public-subnet-"
}

variable "vpc_tags" {
  description = "Tags for the VPC"
  type        = map(string)
  default     = {}
}

variable "igw_tags" {
  description = "Tags for the Internet Gateway"
  type        = map(string)
  default     = {}
}

variable "route_table_tags" {
  description = "Tags for the route table"
  type        = map(string)
  default     = {}
}

variable "subnet_tags" {
  description = "Additional tags for subnets"
  type        = map(string)
  default     = {}
}
