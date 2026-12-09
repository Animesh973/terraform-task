
variable "vpc_id" {
  description = "VPC ID where security group will be created"
  type        = string
}

variable "security_group_name" {
  description = "Name of the security group"
  type        = string
}

variable "security_group_description" {
  description = "Description of security group"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "ssh_source_cidr" {
  description = "CIDR allowed to access SSH"
  type        = string
}
