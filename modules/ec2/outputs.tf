
output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.ec2.id
}

output "private_ip" {
  description = "Private IP address"
  value       = aws_instance.ec2.private_ip
}

output "public_ip" {
  description = "Public IP address"
  value       = aws_instance.ec2.public_ip
}

output "public_dns" {
  description = "Public DNS name"
  value       = aws_instance.ec2.public_dns
}
