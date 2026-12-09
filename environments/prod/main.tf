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

#--------------------VPCs----------------------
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
#---------------------VPCs----------------------


# Get available Availability Zones
data "aws_availability_zones" "available" {
  state = "available"
}

#--------------------------Subnets------------------------------
# Public subnet in VPC 1
module "public_subnet" {
  source            = "../../modules/subnet"
  vpc_id            = module.vpc1.vpc_id
  subnet_name       = "${var.environment}-public-subnet"
  cidr_block        = var.public_subnet_cidr
  availability_zone = data.aws_availability_zones.available.names[0]
  map_public_ip     = true
  environment       = var.environment
}

#Private Subnet in VPC1
module "private_subnet_vpc1" {
  source            = "../../modules/subnet"
  vpc_id            = module.vpc1.vpc_id
  subnet_name       = "${var.environment}-private-subnet-vpc1"
  cidr_block        = var.vpc1_private_subnet_cidr
  availability_zone = data.aws_availability_zones.available.names[0]
  map_public_ip     = false
  environment       = var.environment
}

#Public Subnet in VPC2
module "public_subnet_vpc2" {
  source            = "../../modules/subnet"
  vpc_id            = module.vpc2.vpc_id
  subnet_name       = "${var.environment}-public-subnet-vpc2"
  cidr_block        = var.vpc2_public_subnet_cidr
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
#--------------------------Subnets------------------------------

#--------------------------IGW------------------------------

# Attach IGW to VPC1 Public Subnet
module "internet_gateway" {
  source = "../../modules/internet-gateway"

  vpc_id      = module.vpc1.vpc_id
  igw_name    = "${var.environment}-igw"
  environment = var.environment
}

#Attach IGW to VPC2 Public Subnet 
module "vpc2_igw" {
  source = "../../modules/internet-gateway"

  vpc_id      = module.vpc2.vpc_id
  igw_name    = "${var.environment}-igw-vpc2"
  environment = var.environment
}
#--------------------------IGW------------------------------

#--------------------------RouteTable------------------------------

#Public_Route_table for VPC1
module "public_route_table" {
  source           = "../../modules/route-table"
  vpc_id           = module.vpc1.vpc_id
  route_table_name = "${var.environment}-public-rt"
  environment      = var.environment
}

#Private_Route_Table for VPC1
module "vpc1_private_route_table" {
  source = "../../modules/route-table"

  vpc_id           = module.vpc1.vpc_id
  route_table_name = "${var.environment}-vpc1-private-rt"
  environment      = var.environment
}
#Associate with VPC1 and VPC2
resource "aws_route_table_association" "vpc1_private" {
  subnet_id      = module.private_subnet_vpc1.subnet_id
  route_table_id = module.vpc1_private_route_table.route_table_id
}
resource "aws_route" "vpc1_private_internet" {
  route_table_id         = module.vpc1_private_route_table.route_table_id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = module.vpc1_nat.nat_gateway_id
}
resource "aws_route" "vpc2_private_internet" {
  route_table_id         = module.private_route_table.route_table_id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = module.vpc2_nat.nat_gateway_id
}

#Public_Route_table for VPC2
module "vpc2_public_route_table" {
  source = "../../modules/route-table"

  vpc_id           = module.vpc2.vpc_id
  route_table_name = "${var.environment}-vpc2-public-rt"
  environment      = var.environment
}

#Associate Public subnet
resource "aws_route_table_association" "vpc2_public" {
  subnet_id      = module.public_subnet_vpc2.subnet_id
  route_table_id = module.vpc2_public_route_table.route_table_id
}

resource "aws_route" "vpc2_public_internet" {
  route_table_id         = module.vpc2_public_route_table.route_table_id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = module.vpc2_igw.igw_id
}

# Private route table for VPC2
module "private_route_table" {
  source = "../../modules/route-table"

  vpc_id           = module.vpc2.vpc_id
  route_table_name = "${var.environment}-private-rt"
  environment      = var.environment
}

#Association Public subnet with public route table

resource "aws_route_table_association" "public" {
  subnet_id      = module.public_subnet.subnet_id
  route_table_id = module.public_route_table.route_table_id
}


#Association Private subnet with private route table

resource "aws_route_table_association" "private" {
  subnet_id      = module.private_subnet.subnet_id
  route_table_id = module.private_route_table.route_table_id
}

resource "aws_route" "public_internet" {
  route_table_id         = module.public_route_table.route_table_id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = module.internet_gateway.igw_id
}
#--------------------------RouteTable------------------------------

#Nat-Gateway for VPC1
module "vpc1_nat" {
  source = "../../modules/nat-gateway"

  subnet_id        = module.public_subnet.subnet_id
  nat_gateway_name = "${var.environment}-vpc1-nat"
  environment      = var.environment

  depends_on = [
    aws_route.public_internet
  ]
}

#Nat-gateway for VPC2
module "vpc2_nat" {
  source = "../../modules/nat-gateway"

  subnet_id        = module.public_subnet_vpc2.subnet_id
  nat_gateway_name = "${var.environment}-vpc2-nat"
  environment      = var.environment

  depends_on = [
    aws_route.vpc2_public_internet
  ]
}

# Security groups for public VPC1
module "public_sg" {
  source                     = "../../modules/security-group"
  vpc_id                     = module.vpc1.vpc_id
  security_group_name        = "${var.environment}-bastion-sg"
  security_group_description = "Allow SSH from administrator"
  environment                = var.environment
  ssh_source_cidr            = var.admin_cidr
}

# Security Group for Private EC2
module "private_sg" {
  source = "../../modules/security-group"

  vpc_id                     = module.vpc2.vpc_id
  security_group_name        = "${var.environment}-private-sg"
  security_group_description = "Allow SSH from Bastion"
  environment                = var.environment
  ssh_source_cidr            = "10.20.1.10/32"
}

#Security group for VPC1
module "vpc1_private_sg" {
  source = "../../modules/security-group"

  vpc_id                     = module.vpc1.vpc_id
  security_group_name        = "${var.environment}-vpc1-private-sg"
  security_group_description = "SSH access from Bastion"
  ssh_source_cidr            = "10.20.1.10/32"
  environment                = var.environment
}
resource "aws_vpc_security_group_ingress_rule" "vpc1_private_to_vpc2" {
  security_group_id = module.private_sg.security_group_id

  description = "Allow SSH from VPC1 private EC2"
  ip_protocol = "tcp"
  from_port   = 22
  to_port     = 22
  cidr_ipv4   = "10.20.2.10/32"
}
module "vpc1_private_ec2" {
  source = "../../modules/ec2"

  ami_id        = data.aws_ami.ubuntu.id
  instance_name = "${var.environment}-vpc1-private-ec2"
  instance_type = var.instance_type

  subnet_id         = module.private_subnet_vpc1.subnet_id
  security_group_id = module.vpc1_private_sg.security_group_id

  key_name            = var.key_name
  private_ip          = "10.20.2.10"
  associate_public_ip = false

  environment = var.environment
}
# VPC-Peering

module "vpc_peering" {
  source = "../../modules/vpc-peering"

  requester_vpc_id = module.vpc1.vpc_id
  accepter_vpc_id  = module.vpc2.vpc_id
  peering_name     = "${var.environment}-vpc-peering"
  environment      = var.environment
}
resource "aws_route" "vpc1_private_to_vpc2" {
  route_table_id            = module.vpc1_private_route_table.route_table_id
  destination_cidr_block    = "10.220.0.0/16"
  vpc_peering_connection_id = module.vpc_peering.peering_connection_id
}
resource "aws_route" "vpc2_to_vpc1" {
  route_table_id            = module.private_route_table.route_table_id
  destination_cidr_block    = "10.20.0.0/16"
  vpc_peering_connection_id = module.vpc_peering.peering_connection_id
}
#Route table VPC1 to VPC2
resource "aws_route" "vpc1-to-vpc2" {
  route_table_id            = module.public_route_table.route_table_id
  destination_cidr_block    = "10.220.0.0/16"
  vpc_peering_connection_id = module.vpc_peering.peering_connection_id
}


#EC2 Instance
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

#Bastion EC2

module "bastion_ec2" {
  source = "../../modules/ec2"

  ami_id        = data.aws_ami.ubuntu.id
  instance_name = "${var.environment}-bastion"
  instance_type = var.instance_type

  subnet_id         = module.public_subnet.subnet_id
  security_group_id = module.public_sg.security_group_id

  key_name            = var.key_name
  private_ip          = "10.20.1.10"
  associate_public_ip = true

  environment = var.environment
}

#Private EC2

module "private_ec2" {
  source = "../../modules/ec2"

  ami_id        = data.aws_ami.ubuntu.id
  instance_name = "${var.environment}-private-ec2"
  instance_type = var.instance_type

  subnet_id         = module.private_subnet.subnet_id
  security_group_id = module.private_sg.security_group_id

  key_name             = var.key_name
  private_ip           = "10.220.2.10"
  associate_public_ip  = false
  iam_instance_profile = aws_iam_instance_profile.vpc2_s3_profile.name
  environment          = var.environment
}


#--------------------------Endpoints------------------------------
resource "aws_vpc_endpoint" "vpc2_s3" {
  vpc_id            = module.vpc2.vpc_id
  service_name      = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type = "Gateway"

  route_table_ids = [
    module.private_route_table.route_table_id
  ]

  tags = {
    Name        = "${var.environment}-vpc2-s3-endpoint"
    Environment = var.environment
  }
}


resource "aws_iam_role" "vpc2_s3_role" {
  name = "${var.environment}-vpc2-s3-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "vpc2_s3_policy" {
  name = "${var.environment}-vpc2-s3-policy"
  role = aws_iam_role.vpc2_s3_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "s3:ListBucket",
        "s3:GetObject",
        "s3:PutObject"
      ]
      Resource = [
        "arn:aws:s3:::demo-bucket-vk-18",
        "arn:aws:s3:::demo-bucket-vk-18/*"
      ]
    }]
  })
}

resource "aws_iam_instance_profile" "vpc2_s3_profile" {
  name = "${var.environment}-vpc2-s3-profile"
  role = aws_iam_role.vpc2_s3_role.name
}

backend "s3" {
  bucket       = "terraform-state-272037674678-ap-southeast-2-demo-bucket-vk-18"
  key          = "prod/terraform.tfstate"
  region       = "ap-southeast-2"
  encrypt      = true
  use_lockfile = true
}










