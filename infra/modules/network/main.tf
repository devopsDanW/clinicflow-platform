resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "clinicflow-${var.env_name}-vpc" }
}

resource "aws_subnet" "public" {
  count             = 2
  vpc_id            = aws_vpc.this.id
  cidr_block        = var.public_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]
  tags              = { Name = "clinicflow-${var.env_name}-public-${count.index}" }
}

resource "aws_subnet" "web" {
  count             = 2
  vpc_id            = aws_vpc.this.id
  cidr_block        = var.web_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]
  tags              = { Name = "clinicflow-${var.env_name}-web-${count.index}" }
}

resource "aws_subnet" "app" {
  count             = 2
  vpc_id            = aws_vpc.this.id
  cidr_block        = var.app_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]
  tags              = { Name = "clinicflow-${var.env_name}-app-${count.index}" }
}

resource "aws_subnet" "data" {
  count             = 2
  vpc_id            = aws_vpc.this.id
  cidr_block        = var.data_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]
  tags              = { Name = "clinicflow-${var.env_name}-data-${count.index}" }
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id
  tags   = { Name = "clinicflow-${var.env_name}-igw" }
}

resource "aws_eip" "nat" {
  count  = var.nat_gateway_count
  domain = "vpc"
  tags   = { Name = "clinicflow-${var.env_name}-nat-eip-${count.index}" }
}

resource "aws_nat_gateway" "this" {
  count         = var.nat_gateway_count
  allocation_id = aws_eip.nat[count.index].id
  subnet_id     = aws_subnet.public[count.index].id
  tags          = { Name = "clinicflow-${var.env_name}-nat-${count.index}" }
  depends_on    = [aws_internet_gateway.this]
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
  }
  tags = {
    Name = "clinicflow-${var.env_name}-public-rt"
  }
}

resource "aws_route_table_association" "public" {
  count          = 2
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table" "private" {
  count  = 2
  vpc_id = aws_vpc.this.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.this[count.index % var.nat_gateway_count].id
  }
  tags = {
    Name = "clinicflow-${var.env_name}-private-rt-${count.index}"
  }
}

resource "aws_route_table_association" "web" {
  count          = 2
  subnet_id      = aws_subnet.web[count.index].id
  route_table_id = aws_route_table.private[count.index].id
}

resource "aws_route_table_association" "app" {
  count          = 2
  subnet_id      = aws_subnet.app[count.index].id
  route_table_id = aws_route_table.private[count.index].id
}

resource "aws_route_table" "data" {
  vpc_id = aws_vpc.this.id
  tags   = { Name = "clinicflow-${var.env_name}-data-rt" }
}

resource "aws_route_table_association" "data" {
  count          = 2
  subnet_id      = aws_subnet.data[count.index].id
  route_table_id = aws_route_table.data.id
}

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.this.id
  service_name      = "com.amazonaws.ap-southeast-2.s3"
  vpc_endpoint_type = "Gateway"

  route_table_ids = concat(
    aws_route_table.private[*].id,
    [aws_route_table.data.id]
  )

  tags = {
    Name = "clinicflow-${var.env_name}-s3-endpoint"
  }
}

data "aws_region" "current" {}

locals {
    interface_endpoint_services = toset([
        "ecr.api",
        "ecr.dkr",
        "logs",
        "secretsmanager",
    ])

    vpce_allowed_sources = var.enable_interface_endpoints ? {
        web = var.web_sg_id
        api = var.api_sg_id
    } : {}
}

resource "aws_security_group" "vpc_endpoints" {
    count = var.enable_interface_endpoints ? 1 : 0
    name_prefix = "clinicflow-${var.env_name}-vpce-"
    description = "Interface VPC endpoints: HTTPS from web and API tiers only"
    vpc_id = aws_vpc.this.id

    tags = {
        Name = "clinicflow-${var.env_name}-vpce-sg"
    }

    lifecycle {
      create_before_destroy = true
    }
}

resource "aws_vpc_security_group_ingress_rule" "vpc_endpoints" {
    for_each = local.vpce_allowed_sources
    security_group_id = aws_security_group.vpc_endpoints[0].id
    referenced_security_group_id = each.value
    from_port = 443
    to_port = 443
    ip_protocol = "tcp"
    description = "HTTPS from ${each.key} tier"
}

resource "aws_vpc_endpoint" "interface" {
    for_each = var.enable_interface_endpoints ? local.interface_endpoint_services : toset([])
    vpc_id = aws_vpc.this.id
    service_name = "com.amazonaws.${data.aws_region.current.name}.${each.value}"
    vpc_endpoint_type = "Interface"
    subnet_ids = concat(aws_subnet.web[*].id, aws_subnet.app[*].id)
    security_group_ids = [aws_security_group.vpc_endpoints[0].id]
    private_dns_enabled = true

    tags = {
        Name = "clinicflow-${var.env_name}-${each.value}-endpoint"
    }
}