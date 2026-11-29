# 1. Create VPC
resource "aws_vpc" "travelmemory_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.project_name}-vpc"
  }
}

# 2. Create Internet Gateway
resource "aws_internet_gateway" "travelmemory_igw" {
  vpc_id = aws_vpc.travelmemory_vpc.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

# 3. Create Public Subnet
resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.travelmemory_vpc.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-public-subnet"
    Type = "Public"
  }
}

# 4. Create Private Subnet
resource "aws_subnet" "private_subnet" {
  vpc_id                  = aws_vpc.travelmemory_vpc.id
  cidr_block              = var.private_subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.project_name}-private-subnet"
    Type = "Private"
  }
}

# 5. Create Public Route Table
resource "aws_route_table" "public_route_table" {
  vpc_id = aws_vpc.travelmemory_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.travelmemory_igw.id
  }

  tags = {
    Name = "${var.project_name}-public-rt"
  }
}

# 6. Associate Public Subnet with Route Table
resource "aws_route_table_association" "public_association" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_route_table.id
}

# 7. Allocate Elastic IP for NAT Gateway
resource "aws_eip" "nat_eip" {
  domain = "vpc"

  depends_on = [
    aws_internet_gateway.travelmemory_igw
  ]

  tags = {
    Name = "${var.project_name}-nat-eip"
  }
}

# 8. Create NAT Gateway
resource "aws_nat_gateway" "travelmemory_nat" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.public_subnet.id

  tags = {
    Name = "${var.project_name}-nat-gateway"
  }

  depends_on = [
    aws_internet_gateway.travelmemory_igw
  ]
}

# 9. Create Private Route Table
resource "aws_route_table" "private_route_table" {
  vpc_id = aws_vpc.travelmemory_vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.travelmemory_nat.id
  }

  tags = {
    Name = "${var.project_name}-private-rt"
  }
}

# 10. Associate Private Subnet with Route Table
resource "aws_route_table_association" "private_association" {
  subnet_id      = aws_subnet.private_subnet.id
  route_table_id = aws_route_table.private_route_table.id
}

