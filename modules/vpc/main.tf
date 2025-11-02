# -------------------- VPC --------------------
resource "aws_vpc" "main" {
  cidr_block                       = var.vpc_cidr
  enable_dns_support               = true
  enable_dns_hostnames             = true
  instance_tenancy                 = "default"
  assign_generated_ipv6_cidr_block = true

  tags = merge(
    {
      Name = var.vpc_name
    },
    var.vpc_tags
  )
}

# -------------------- Internet Gateway --------------------
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    {
      Name = "${var.vpc_name}-igw"
    },
    var.igw_tags
  )
}

# -------------------- Public Route Table --------------------
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    {
      Name = "${var.vpc_name}-public-rt"
    },
    var.route_table_tags
  )
}

# -------------------- Routes --------------------
resource "aws_route" "ipv4_internet_access" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}

resource "aws_route" "ipv6_internet_access" {
  route_table_id              = aws_route_table.public.id
  destination_ipv6_cidr_block = "::/0"
  gateway_id                  = aws_internet_gateway.main.id
}

# -------------------- Public Subnets --------------------
# Automatically detect all availability zones in the region
data "aws_availability_zones" "available" {
  state = "available"
}

# Dynamically create subnets based on CIDR list and AZs
resource "aws_subnet" "public" {
  for_each = {
    for idx, cidr in var.subnet_cidrs :
    idx => {
      cidr = cidr
      az   = data.aws_availability_zones.available.names[idx]
    }
  }

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = true

  tags = merge(
    {
      Name = "${var.subnet_tags_prefix}${each.value.az}"
    },
    var.subnet_tags
  )
}

# -------------------- Route Table Associations --------------------
resource "aws_route_table_association" "public" {
  for_each       = aws_subnet.public
  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

# -------------------- VPC Endpoint for S3 --------------------
resource "aws_vpc_endpoint" "s3" {
  vpc_id              = aws_vpc.main.id
  service_name        = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type   = "Gateway"
  route_table_ids     = [aws_route_table.public.id]
  private_dns_enabled = false

  policy = jsonencode({
    Version = "2008-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = "*"
        Action    = "*"
        Resource  = "*"
      }
    ]
  })

  tags = merge(
    {
      Name = "${var.vpc_name}-s3-endpoint"
    },
    var.vpc_tags
  )
}
