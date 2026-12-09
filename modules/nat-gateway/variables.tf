variable "subnet_id" {
  description = "Public subnet where NAT Gateway will be created"
  type        = string
}

variable "nat_gateway_name" {
  description = "Name of NAT Gateway"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}