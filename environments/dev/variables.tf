
variable "environment" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "vpc1_cidr" {
  type = string
}

variable "vpc2_cidr" {
  type = string
}

variable "public_subnet_cidr" {
  type = string
}

variable "private_subnet_cidr" {
  type = string
}

variable "admin_cidr" {
  type = string
}

variable "key_name" {
  type = string
}

variable "instance_type" {
  type = string
}
variable "vpc1_private_subnet_cidr" {
  type = string
}

variable "vpc2_public_subnet_cidr" {
  type = string
}