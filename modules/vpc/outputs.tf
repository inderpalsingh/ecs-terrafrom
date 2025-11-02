# -------------------- Outputs --------------------
# output "public_subnet_ids" {
#   value = [for s in aws_subnet.public : s.id]
# }

output "route_table_id" {
  value = aws_route_table.public.id
}

output "subnet_ids" {
  value = [for s in aws_subnet.public : s.id]
}

output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "List of public subnet IDs"
  value       = [for subnet in aws_subnet.public : subnet.id]
}

output "public_subnet_cidr_blocks" {
  description = "List of public subnet CIDR blocks"
  value       = [for subnet in aws_subnet.public : subnet.cidr_block]
}

output "vpc_cidr_block" {
  description = "The CIDR block of the VPC"
  value       = aws_vpc.main.cidr_block
}
