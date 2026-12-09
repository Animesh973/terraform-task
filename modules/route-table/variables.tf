
variable "vpc_id" {
  description = "VPC ID for the route table"
  type        = string
}

variable "route_table_name" {
  description = "Name of the route table"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}
