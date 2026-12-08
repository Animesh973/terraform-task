terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

#VPC1
module "vpc1" {
  source      = "../../modules/vpc"
  vpc_name    = "${var.environment}-vpc1"
  cidr_block  = var.vpc1_cidr
  environment = var.environment
}

#VPC2
module "vpc2" {
  source      = "../../modules/vpc"
  vpc_name    = "${var.environment}-vpc2"
  cidr_block  = var.vpc2_cidr
  environment = var.environment
}

# Get available Availability Zones
data "aws_availability_zones" "available" {
  state = "available"
}

# Public subnet in VPC 1
module "public_subnet" {
  source = "../../modules/subnet"

  vpc_id            = module.vpc1.vpc_id
  subnet_name       = "${var.environment}-public-subnet"
  cidr_block        = var.public_subnet_cidr
  availability_zone = data.aws_availability_zones.available.names[0]
  map_public_ip     = true
  environment       = var.environment
}

# Private subnet in VPC 2
module "private_subnet" {
  source = "../../modules/subnet"

  vpc_id            = module.vpc2.vpc_id
  subnet_name       = "${var.environment}-private-subnet"
  cidr_block        = var.private_subnet_cidr
  availability_zone = data.aws_availability_zones.available.names[0]
  map_public_ip     = false
  environment       = var.environment
}
