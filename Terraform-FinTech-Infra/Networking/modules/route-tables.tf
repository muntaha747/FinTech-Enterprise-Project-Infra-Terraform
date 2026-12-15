resource "aws_route_table" "public_rt" {
  for_each = local.public_rt_vpcs
  vpc_id   = aws_vpc.fintech_vpcs[each.key].id
  tags     = { Name = "${each.key}-public-rt" }
}


# 2. Route: all internet traffic (0.0.0.0/0) goes to that VPC's IGW
resource "aws_route" "public_internet" {
  for_each               = local.public_rt_vpcs
  route_table_id         = aws_route_table.public_rt[each.key].id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.fintech_internet_gateway[each.key].id
}


resource "aws_route_table_association" "public_subnet_rt_association" {
  for_each       = local.public_subnets
  subnet_id      = aws_subnet.public_subnet[each.key].id
  route_table_id = aws_route_table.public_rt[each.value.vpc_name].id
}


################################ Private Route Table #####################################
resource "aws_route_table" "private_rt" {
  for_each = local.private_rt_vpcs
  vpc_id   = aws_vpc.fintech_vpcs[each.value.vpc_name].id
  tags     = { Name = "${each.key}-private-rt" }
}


resource "aws_route_table_association" "private_subnet_rt_association" {
  for_each       = local.private_subnets
  subnet_id      = aws_subnet.private_subnet[each.key].id
  route_table_id = aws_route_table.private_rt["${each.value.vpc_name}-${each.value.az}"].id
}


resource "aws_route" "private_nat" {
  for_each               = local.nat_vpc
  route_table_id         = aws_route_table.private_rt[each.key].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.fintech_nat_gateway["${each.key}"].id
}