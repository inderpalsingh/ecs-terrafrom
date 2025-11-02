# -------------------- Outputs --------------------
output "vpc_id" {
  value = aws_vpc.main.id
}

output "public_subnet_ids" {
  value = [for s in aws_subnet.public : s.id]
}

output "route_table_id" {
  value = aws_route_table.public.id
}

output "vpc_cidr_block" {
  value = aws_vpc.main.cidr_block
}


output "subnet_ids" {
  value = [for s in aws_subnet.public : s.id]
}
