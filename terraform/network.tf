
data "aws_availability_zones" "available" {
  state = "available"
}


# VPC
resource "aws_vpc" "lab_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(local.common_tags, {
    Name = "${var.environment_name}-vpc"
  })
}

# Subnets
resource "aws_subnet" "public_a" {
  vpc_id                  = aws_vpc.lab_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = merge(local.common_tags, {
    Name = "${var.environment_name}-public-subnet-a"
  })
}

resource "aws_subnet" "public_b" {
  vpc_id                  = aws_vpc.lab_vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = data.aws_availability_zones.available.names[1]
  map_public_ip_on_launch = true

  tags = merge(local.common_tags, {
    Name = "${var.environment_name}-public-subnet-b"
  })
}

resource "aws_subnet" "private_a" {
  vpc_id                  = aws_vpc.lab_vpc.id
  cidr_block              = "10.0.11.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = false

  tags = merge(local.common_tags, {
    Name = "${var.environment_name}-private-subnet-a"
  })
}

resource "aws_subnet" "private_b" {
  vpc_id                  = aws_vpc.lab_vpc.id
  cidr_block              = "10.0.12.0/24"
  availability_zone       = data.aws_availability_zones.available.names[1]
  map_public_ip_on_launch = false

  tags = merge(local.common_tags, {
    Name = "${var.environment_name}-private-subnet-b"
  })
}

# Internet Gateway
resource "aws_internet_gateway" "aws_igw" {
  vpc_id = aws_vpc.lab_vpc.id

  tags = merge(local.common_tags, {
    Name = "${var.environment_name}-igw"
  })
}

# Route Tables
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.lab_vpc.id

  tags = merge(local.common_tags, {
    Name = "${var.environment_name}-public-rt"
  })
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.lab_vpc.id

  tags = merge(local.common_tags, {
    Name = "${var.environment_name}-private-rt"
  })
}

# Routes & Associations
resource "aws_route" "public_default" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.aws_igw.id
}

resource "aws_route" "private_default" {
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat.id
}

resource "aws_route_table_association" "public_a" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_b" {
  subnet_id      = aws_subnet.public_b.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private_a" {
  subnet_id      = aws_subnet.private_a.id
  route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "private_b" {
  subnet_id      = aws_subnet.private_b.id
  route_table_id = aws_route_table.private.id
}

# Network ACLs
resource "aws_network_acl" "private" {
  vpc_id = aws_vpc.lab_vpc.id

  tags = merge(local.common_tags, {
    Name = "${var.environment_name}-private-nacl"
  })
}

resource "aws_network_acl_rule" "inbound_http_from_public_a" {
  network_acl_id = aws_network_acl.private.id
  rule_number    = 100
  protocol       = "tcp"
  rule_action    = "allow"
  egress         = false
  cidr_block     = "10.0.1.0/24"
  from_port      = 80
  to_port        = 80
}

resource "aws_network_acl_rule" "inbound_http_from_public_b" {
  network_acl_id = aws_network_acl.private.id
  rule_number    = 110
  protocol       = "tcp"
  rule_action    = "allow"
  egress         = false
  cidr_block     = "10.0.2.0/24"
  from_port      = 80
  to_port        = 80
}

resource "aws_network_acl_rule" "inbound_ephemeral_tcp" {
  network_acl_id = aws_network_acl.private.id
  rule_number    = 120
  protocol       = "tcp"
  rule_action    = "allow"
  egress         = false
  cidr_block     = "0.0.0.0/0"
  from_port      = 1024
  to_port        = 65535
}

resource "aws_network_acl_rule" "inbound_ephemeral_udp" {
  network_acl_id = aws_network_acl.private.id
  rule_number    = 130
  protocol       = "udp"
  rule_action    = "allow"
  egress         = false
  cidr_block     = "0.0.0.0/0"
  from_port      = 1024
  to_port        = 65535
}

resource "aws_network_acl_rule" "outbound_ephemeral_to_public_a" {
  network_acl_id = aws_network_acl.private.id
  rule_number    = 100
  protocol       = "tcp"
  rule_action    = "allow"
  egress         = true
  cidr_block     = "10.0.1.0/24"
  from_port      = 1024
  to_port        = 65535
}

resource "aws_network_acl_rule" "outbound_ephemeral_to_public_b" {
  network_acl_id = aws_network_acl.private.id
  rule_number    = 110
  protocol       = "tcp"
  rule_action    = "allow"
  egress         = true
  cidr_block     = "10.0.2.0/24"
  from_port      = 1024
  to_port        = 65535
}

resource "aws_network_acl_rule" "outbound_http" {
  network_acl_id = aws_network_acl.private.id
  rule_number    = 120
  protocol       = "tcp"
  rule_action    = "allow"
  egress         = true
  cidr_block     = "0.0.0.0/0"
  from_port      = 80
  to_port        = 80
}

resource "aws_network_acl_rule" "outbound_https" {
  network_acl_id = aws_network_acl.private.id
  rule_number    = 130
  protocol       = "tcp"
  rule_action    = "allow"
  egress         = true
  cidr_block     = "0.0.0.0/0"
  from_port      = 443
  to_port        = 443
}

resource "aws_network_acl_rule" "outbound_dns_udp" {
  network_acl_id = aws_network_acl.private.id
  rule_number    = 140
  protocol       = "udp"
  rule_action    = "allow"
  egress         = true
  cidr_block     = "0.0.0.0/0"
  from_port      = 53
  to_port        = 53
}

resource "aws_network_acl_rule" "outbound_dns_tcp" {
  network_acl_id = aws_network_acl.private.id
  rule_number    = 150
  protocol       = "tcp"
  rule_action    = "allow"
  egress         = true
  cidr_block     = "0.0.0.0/0"
  from_port      = 53
  to_port        = 53
}

resource "aws_network_acl_association" "private_a" {
  network_acl_id = aws_network_acl.private.id
  subnet_id      = aws_subnet.private_a.id

  depends_on = [
    aws_network_acl_rule.inbound_http_from_public_a,
    aws_network_acl_rule.inbound_http_from_public_b,
    aws_network_acl_rule.inbound_ephemeral_tcp,
    aws_network_acl_rule.inbound_ephemeral_udp,
    aws_network_acl_rule.outbound_ephemeral_to_public_a,
    aws_network_acl_rule.outbound_ephemeral_to_public_b,
    aws_network_acl_rule.outbound_http,
    aws_network_acl_rule.outbound_https,
    aws_network_acl_rule.outbound_dns_udp,
    aws_network_acl_rule.outbound_dns_tcp
  ]
}

resource "aws_network_acl_association" "private_b" {
  network_acl_id = aws_network_acl.private.id
  subnet_id      = aws_subnet.private_b.id

  depends_on = [
    aws_network_acl_rule.inbound_http_from_public_a,
    aws_network_acl_rule.inbound_http_from_public_b,
    aws_network_acl_rule.inbound_ephemeral_tcp,
    aws_network_acl_rule.inbound_ephemeral_udp,
    aws_network_acl_rule.outbound_ephemeral_to_public_a,
    aws_network_acl_rule.outbound_ephemeral_to_public_b,
    aws_network_acl_rule.outbound_http,
    aws_network_acl_rule.outbound_https,
    aws_network_acl_rule.outbound_dns_udp,
    aws_network_acl_rule.outbound_dns_tcp
  ]
}

# Elastic IP & NAT Gateway
resource "aws_eip" "nat" {
  domain = "vpc"

  tags = merge(local.common_tags, {
    Name = "${var.environment_name}-nat-eip"
  })
}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public_a.id

  depends_on = [
    aws_route.public_default,
    aws_route_table_association.public_a
  ]

  tags = merge(local.common_tags, {
    Name = "${var.environment_name}-nat-gateway"
  })
}
