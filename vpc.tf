// VPCs -------------------------------------

resource "aws_vpc" "vpc" {
  cidr_block           = "10.0.0.0/16"
  instance_tenancy     = "default"
  enable_dns_support   = true
  enable_dns_hostnames = true

}

// Internet Gateway -------------------------

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.vpc.id

  tags = {
    Name = "igw"
  }
}

// Elastic IP for NAT Gateway ---------------

resource "aws_eip" "nat_a" {
  domain     = "vpc"
  depends_on = [aws_vpc.vpc]
}

resource "aws_eip" "nat_b" {
  domain     = "vpc"
  depends_on = [aws_vpc.vpc]
}

// NAT Gateway 1 ----------------------

resource "aws_nat_gateway" "nat-az-a" {
  subnet_id     = aws_subnet.public-1.id
  allocation_id = aws_eip.nat_a.id

  depends_on = [
    aws_subnet.public-1
  ]
}

resource "aws_nat_gateway" "nat-az-b" {
  subnet_id     = aws_subnet.public-2.id
  allocation_id = aws_eip.nat_b.id

  depends_on = [
    aws_subnet.public-2
  ]
}

# --------- Public Subnets ---------

resource "aws_subnet" "public-1" {
  vpc_id                  = aws_vpc.vpc.id
  #cidr_block              = "10.0.0.0/24"
  cidr_block              = cidrsubnet(var.vpc_cidr_block, 8, 0) # First /24 Subnet VPC CIDR Range
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = "true"

  tags = {
    Name = "public-1"
  }
}

resource "aws_subnet" "public-2" {
  vpc_id                  = aws_vpc.vpc.id
  #cidr_block              = "10.0.1.0/24"
  cidr_block              = cidrsubnet(var.vpc_cidr_block, 8, 1) # Second /24 Subnet VPC CIDR Range
  availability_zone       = "${var.aws_region}b"
  map_public_ip_on_launch = "true"

  tags = {
    Name = "public-2"
  }
}

# --------- Public Subnets Route Table and Associations ---------

resource "aws_route_table" "rt-public-a" {
  vpc_id = aws_vpc.vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

}

resource "aws_route_table" "rt-public-b" {
  vpc_id = aws_vpc.vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

}

resource "aws_route_table_association" "rta-public_aza" {
  subnet_id      = aws_subnet.public-1.id
  route_table_id = aws_route_table.rt-public-a.id
}

resource "aws_route_table_association" "rta-public_azb" {
  subnet_id      = aws_subnet.public-2.id
  route_table_id = aws_route_table.rt-public-b.id
}

# --------- Web Subnets ---------

resource "aws_subnet" "web-1" {
  vpc_id                  = aws_vpc.vpc.id
  #cidr_block              = "10.0.2.0/24"
  cidr_block              = cidrsubnet(var.vpc_cidr_block, 8, 2) # Third /24 Subnet VPC CIDR Range
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = "false"

  tags = {
    Name = "web-1"
  }
}

resource "aws_subnet" "web-2" {
  vpc_id                  = aws_vpc.vpc.id
  #cidr_block              = "10.0.3.0/24"
  cidr_block              = cidrsubnet(var.vpc_cidr_block, 8, 3) # Fourth /24 Subnet VPC CIDR Range
  availability_zone       = "${var.aws_region}b"
  map_public_ip_on_launch = "false"

  tags = {
    Name = "web-2"
  }
}

# --------- Web Subnets Route Table and Associations ---------

resource "aws_route_table" "rt-web-a" {
  vpc_id = aws_vpc.vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat-az-a.id
  }

}

resource "aws_route_table" "rt-web-b" {
  vpc_id = aws_vpc.vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat-az-b.id
  }

}

resource "aws_route_table_association" "rta-web_aza" {
  subnet_id      = aws_subnet.web-1.id
  route_table_id = aws_route_table.rt-web-a.id
}

resource "aws_route_table_association" "rta-web_azb" {
  subnet_id      = aws_subnet.web-2.id
  route_table_id = aws_route_table.rt-web-b.id
}

# --------- DB Subnets ---------

resource "aws_subnet" "database-1" {
  vpc_id                  = aws_vpc.vpc.id
  #cidr_block              = "10.0.4.0/24"
  cidr_block              = cidrsubnet(var.vpc_cidr_block, 8, 4) # Fifth /24 Subnet VPC CIDR Range
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = "false"

  tags = {
    Name = "database-1"
  }
}

resource "aws_subnet" "database-2" {
  vpc_id                  = aws_vpc.vpc.id
  #cidr_block              = "10.0.5.0/24"
  cidr_block              = cidrsubnet(var.vpc_cidr_block, 8, 5) # Sixth /24 Subnet VPC CIDR Range
  availability_zone       = "${var.aws_region}b"
  map_public_ip_on_launch = "false"

  tags = {
    Name = "database-2"
  }
}

# --------- DB Subnets Route Table and Associations ---------

resource "aws_route_table" "rt-db-a" {
  vpc_id = aws_vpc.vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat-az-a.id
  }

}

resource "aws_route_table" "rt-db-b" {
  vpc_id = aws_vpc.vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat-az-b.id
  }

}

resource "aws_route_table_association" "rta-db_aza" {
  subnet_id      = aws_subnet.database-1.id
  route_table_id = aws_route_table.rt-db-a.id
}

resource "aws_route_table_association" "rta-db_azb" {
  subnet_id      = aws_subnet.database-2.id
  route_table_id = aws_route_table.rt-db-b.id
}