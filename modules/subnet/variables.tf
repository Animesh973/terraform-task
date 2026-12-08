
variable "vpc_id" {
  description = "ID of the VPC where subnet will be created"
  type        = string
}

variable "subnet_name" {
  description = "Name of the subnet"
  type        = string
}

variable "cidr_block" {
  description = "CIDR block of the subnet"
  type        = string
}

variable "availability_zone" {
  description = "Availability Zone for the subnet"
  type        = string
}

variable "map_public_ip" {
  description = "Whether instances launched here get public IPs automatically"
  type        = bool
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}
