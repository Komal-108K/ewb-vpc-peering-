############################################################
# EWB Cloud Labs / Project 01 / AWS VPC Peering
# Network layer: VPC A, VPC B, subnets, IGW, route tables
############################################################

locals {
  az = var.availability_zone != "" ? var.availability_zone : data.aws_availability_zones.available.names[0]

  # Address plan (workbook p.4)
  vpc_a_cidr      = "10.10.0.0/16"
  a_public_cidr   = "10.10.1.0/24"
  a_private_cidr  = "10.10.2.0/24"
  vpc_b_cidr      = "10.20.0.0/16"
  b_private_cidr  = "10.20.1.0/24"
  bastion_ip      = "10.10.1.10"
  app_a_ip        = "10.10.2.10"
  app_b_ip        = "10.20.1.10"
}

data "aws_availability_zones" "available" {
  state = "available"
}

# ---------------- VPC A ----------------
resource "aws_vpc" "a" {
  cidr_block           = local.vpc_a_cidr
  instance_tenancy     = "default"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "ewb-vpc-a" }
}

resource "aws_subnet" "a_public" {
  vpc_id                  = aws_vpc.a.id
  cidr_block              = local.a_public_cidr
  availability_zone       = local.az
  map_public_ip_on_launch = false # public IP is set per-instance on the bastion only
  tags                    = { Name = "ewb-a-public" }
}

resource "aws_subnet" "a_private" {
  vpc_id                  = aws_vpc.a.id
  cidr_block              = local.a_private_cidr
  availability_zone       = local.az
  map_public_ip_on_launch = false
  tags                    = { Name = "ewb-a-private" }
}

resource "aws_internet_gateway" "a" {
  vpc_id = aws_vpc.a.id
  tags   = { Name = "ewb-igw-a" }
}

# Public route table: local (implicit) + 0.0.0.0/0 -> IGW
resource "aws_route_table" "a_public" {
  vpc_id = aws_vpc.a.id
  tags   = { Name = "ewb-rt-a-public" }
}

resource "aws_route" "a_public_internet" {
  route_table_id         = aws_route_table.a_public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.a.id
}

resource "aws_route_table_association" "a_public" {
  subnet_id      = aws_subnet.a_public.id
  route_table_id = aws_route_table.a_public.id
}

# Private route table: local route only until peering is enabled
resource "aws_route_table" "a_private" {
  vpc_id = aws_vpc.a.id
  tags   = { Name = "ewb-rt-a-private" }
}

resource "aws_route_table_association" "a_private" {
  subnet_id      = aws_subnet.a_private.id
  route_table_id = aws_route_table.a_private.id
}

# ---------------- VPC B (no internet gateway) ----------------
resource "aws_vpc" "b" {
  cidr_block           = local.vpc_b_cidr
  instance_tenancy     = "default"
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "ewb-vpc-b" }
}

resource "aws_subnet" "b_private" {
  vpc_id                  = aws_vpc.b.id
  cidr_block              = local.b_private_cidr
  availability_zone       = local.az
  map_public_ip_on_launch = false
  tags                    = { Name = "ewb-b-private" }
}

resource "aws_route_table" "b_private" {
  vpc_id = aws_vpc.b.id
  tags   = { Name = "ewb-rt-b-private" }
}

resource "aws_route_table_association" "b_private" {
  subnet_id      = aws_subnet.b_private.id
  route_table_id = aws_route_table.b_private.id
}
