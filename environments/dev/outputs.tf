output "environment" {
  value = var.environment
}

output "aws_region" {
  value = var.aws_region
}

output "vpc1_id" {
  value = module.vpc1.vpc_id
}

output "vpc2_id" {
  value = module.vpc2.vpc_id
}

output "vpc1_cidr" {
  value = module.vpc1.vpc_cidr
}

output "vpc2_cidr" {
  value = module.vpc2.vpc_cidr
}

output "public_subnet_id" {
  value = module.public_subnet.subnet_id
}
output "private_subnet_id" {
  value = module.private_subnet.subnet_id
}