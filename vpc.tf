resource "aws_vpc" "main" {
  cidr_block       = var.vpc_cidr
  instance_tenancy = "default"
  enable_dns_hostnames = true

  tags = merge (
    local.common_tags,
    var.vpc_tags,
    {
        Name = local.common_name_suffix
    }
  )
}

# attaching vpc to IGW

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = merge (
    local.common_tags,
    var.igw_tags,
    {
        Name = local.common_name_suffix
    }
  )
}

#public subnets
resource "aws_subnet" "public" {
  count = length(var.public_subnet_cidrs)  
  vpc_id     = aws_vpc.main.id
  cidr_block = var.public_subnet_cidrs[count.index]
  availability_zone = local.az_zones[count.index]
  map_public_ip_on_launch  = true

  tags = merge (
    var.public_subnet_tags,
    local.common_tags,
    {
        Name = "${local.common_name_suffix}-public-${local.az_zones[count.index]}" #roboshop-dev-public-us-east-1a
    }
  )
}

#privte subnets
resource "aws_subnet" "private" {
  count = length(var.private_subnet_cidrs)  
  vpc_id     = aws_vpc.main.id
  cidr_block = var.private_subnet_cidrs[count.index]
  availability_zone = local.az_zones[count.index]
 
   tags = merge (
    var.private_subnet_tags,
    local.common_tags,
    {
        Name = "${local.common_name_suffix}-private-${local.az_zones[count.index]}" #roboshop-dev-public-us-east-1a
    }
  )
}

# database subnets
resource "aws_subnet" "database" {
  count = length(var.database_subnet_cidrs)  
  vpc_id     = aws_vpc.main.id
  cidr_block = var.database_subnet_cidrs[count.index]
  availability_zone = local.az_zones[count.index]
 
   tags = merge (
    var.database_subnet_tags,
    local.common_tags,
    {
        Name = "${local.common_name_suffix}-database-${local.az_zones[count.index]}" #roboshop-dev-public-us-east-1a
    }
  )
}

# route table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = merge (
    local.common_tags,
    var.public_rt_tags,
    {
        Name = "${local.common_name_suffix}-public"
    }
  )
}

# route table
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  tags = merge (
    local.common_tags,
    var.private_rt_tags,
    {
        Name = "${local.common_name_suffix}-private"
    }
  )
}

# route table
resource "aws_route_table" "databae" {
  vpc_id = aws_vpc.main.id

  tags = merge (
    local.common_tags,
    var.database_rt_tags,
    {
        Name = "${local.common_name_suffix}-databae"
    }
  )
}

# public route

resource "aws_route" "public" {
  route_table_id            = aws_route_table.public.id
  destination_cidr_block    = "0.0.0.0/0"
  gateway_id = aws_internet_gateway.main.id
}

#eip
resource "aws_eip" "nat" {
  domain   = "vpc"

  tags = merge (
    local.common_tags,
    var.eip_nat_tags,
    {
        Name = "${local.common_name_suffix}-nat"
    }
  )
}

#nat

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public[0].id

  tags = merge (
    local.common_tags,
    var.nat_gw_tags,
    {
        Name = "${local.common_name_suffix}"
    }
  )

  # To ensure proper ordering, it is recommended to add an explicit dependency
  # on the Internet Gateway for the VPC.
  depends_on = [aws_internet_gateway.main]
}

resource "aws_route" "private" {
  route_table_id            = aws_route_table.private.id
  destination_cidr_block    = "0.0.0.0/0"
  nat_gateway_id = aws_nat_gateway.nat.id
}

resource "aws_route" "database" {
  route_table_id            = aws_route_table.databae.id
  destination_cidr_block    = "0.0.0.0/0"
  nat_gateway_id = aws_nat_gateway.nat.id
}

# public subnet and public route table association
resource "aws_route_table_association" "public" {
  count = length(var.public_subnet_cidrs)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# private subnet and private route table association
resource "aws_route_table_association" "private" {
  count = length(var.private_subnet_cidrs)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}

# database subnet and database route table association
resource "aws_route_table_association" "database" {
  count = length(var.database_subnet_cidrs)
  subnet_id      = aws_subnet.database[count.index].id
  route_table_id = aws_route_table.databae.id
}