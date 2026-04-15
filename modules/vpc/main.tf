locals {
  az_to_pub_subnet = {
    for key, config in var.vpc_subnet_config_pub : config.az => key
  }
  private_to_nat_map = {
    for pri_key, pri_config in var.vpc_subnet_config_pri : 
    pri_key => local.az_to_pub_subnet[pri_config.az]
  }
}


/* Creates a Custom VPC */
resource "aws_vpc" "main" {
  cidr_block       = var.ipv4_cidr
  instance_tenancy = var.vpc_tenancy

  tags = {
    Name = var.vpc_name
  }
}

output "vpc_id" {
  value = aws_vpc.main.id
}

/* Creates Public subnets for the Custom VPC*/
resource "aws_subnet" "public" {
  for_each = var.vpc_subnet_config_pub

  vpc_id            = aws_vpc.main.id
  availability_zone = each.value.az
  cidr_block        = each.value.subnet

  tags = {
    Name     = each.key,
    Type     = "Public",
    Creation = "Terraform"
  }
}

/* Creates Private subnets for the Custom VPC*/
resource "aws_subnet" "private" {
  for_each = var.vpc_subnet_config_pri

  vpc_id            = aws_vpc.main.id
  availability_zone = each.value.az
  cidr_block        = each.value.subnet

  tags = {
    Name     = each.key,
    Type     = "Private",
    Creation = "Terraform"
  }
}

/* Creates an Internet Gateway Resource*/
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = var.int_gwy_name
  }
}

/* Creates a Public Route Table */
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "CorpProd Public Route Table"
  }
}

/* Creates subnet associations */
resource "aws_route_table_association" "public" {
for_each = var.vpc_subnet_config_pub
  subnet_id      = aws_subnet.public[each.key].id
  route_table_id = aws_route_table.public.id
}

/* Creates a NAT Gateway */
# 1. Create Elastic IP one in each public subnet
resource "aws_eip" "nat" {
  for_each = var.vpc_subnet_config_pub
  domain   = "vpc"

  tags = {
    Name = "eip-${each.key}"
  }
}

# 2. Create two NAT Gateways in your public subnets
resource "aws_nat_gateway" "main" {
  for_each      = var.vpc_subnet_config_pub
  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = aws_subnet.public[each.key].id

  tags = {
    Name = "nat-gw-${each.key}"
  }

  # Ensure the Internet Gateway exists before creating the NAT Gateways
  depends_on = [aws_internet_gateway.main]
}


/* Creates a Private Route Table */
resource "aws_route_table" "private" {
  for_each = var.vpc_subnet_config_pri
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "CorpProd Private Route Table"
  }
}


/* Creates subnet associations */
resource "aws_route_table_association" "private" {
for_each = var.vpc_subnet_config_pri
  subnet_id      = aws_subnet.private[each.key].id
  route_table_id = aws_route_table.private[each.key].id
}

/*Associates Subnet with nat_gateway*/

resource "aws_route" "private_nat_route" {
  for_each = local.private_to_nat_map
  route_table_id         = aws_route_table.private[each.key].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.main[each.value].id
}


/*------------------------------ 
VPC Variables
------------------------------*/
variable "ipv4_cidr" {
  description = "IPv4 CIDR Block for the new VPC"
}
variable "vpc_tenancy" {
  description = "tenancy for the new vpc"
  default     = "default"
}
variable "vpc_name" {
  description = "Name needed to be added as a tag during VPC creation"
}
variable "vpc_subnet_config_pub" {

}
variable "vpc_subnet_config_pri" {

}

variable "int_gwy_name" {

}
