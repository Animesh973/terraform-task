output "security_group_id" {
  value = aws_security_group.sg.id
}
output "security_group_name" {
  description = "Name of the security group"
  value       = aws_security_group.sg.name
}