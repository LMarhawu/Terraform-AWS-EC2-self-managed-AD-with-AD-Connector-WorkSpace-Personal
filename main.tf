provider "aws" {
  region = var.aws_region
}

resource "aws_vpc" "marhawu_vpc" {
  cidr_block = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "marhawu_vpc"
  }
  
}

resource "aws_eip" "marhawu_eip" {
  domain = "vpc"
}

resource "aws_internet_gateway" "marhawu_igw" {
  vpc_id = aws_vpc.marhawu_vpc.id

  tags = {
    Name = "marhawu_igw"
  }
  
}

resource "aws_nat_gateway" "marhawu_nat" {
  allocation_id = aws_eip.marhawu_eip.id
  subnet_id     = aws_subnet.public[0].id

  tags = {
    Name = "marhawu_nat"
  }
  
}

resource "aws_subnet" "public" {
  count                   = length(var.public_subnet_cidrs)
  vpc_id                  = aws_vpc.marhawu_vpc.id
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name = "marhawu_public_subnet_${count.index + 1}"
  }
  
}

resource "aws_subnet" "private" {
    count             = length(var.private_subnet_cidrs)
    vpc_id            = aws_vpc.marhawu_vpc.id
    cidr_block        = var.private_subnet_cidrs[count.index]
    availability_zone = var.availability_zones[count.index]
    
    tags = {
        Name = "marhawu_private_subnet_${count.index + 1}"
    }
  
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.marhawu_vpc.id

  route {
    cidr_block = "0.0.0.0/0"  
    gateway_id = aws_internet_gateway.marhawu_igw.id
  }
  tags = {
    Name = "marhawu_public_rt"
  }
}

resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.marhawu_vpc.id

  route {
    cidr_block = "0.0.0.0/0"  
    nat_gateway_id = aws_nat_gateway.marhawu_nat.id
  }
  tags = {
    Name = "marhawu_private_rt"
  }
}

resource "aws_route_table_association" "public_assoc" {
  count          = length(aws_subnet.public)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public_rt.id
  
}

resource "aws_route_table_association" "private_assoc" {
  count          = length(aws_subnet.private)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private_rt.id

}

