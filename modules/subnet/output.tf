output "subnet_id" {
  description = "Subnet Id"
  value       = aws_subnet.main.id
}

output "subnet_cidr" {
  description = "CIDR block of the subnet"
  value       = aws_subnet.main.cidr_block
}