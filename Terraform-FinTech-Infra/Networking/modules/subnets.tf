resource "aws_subnet" "public_subnet" {
  for_each                = local.public_subnets
  vpc_id                  = aws_vpc.fintech_vpcs[each.value.vpc_name].id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = each.value.map_public_ip_on_launch
}


resource "aws_subnet" "private_subnet" {
  for_each                = local.private_subnets
  vpc_id                  = aws_vpc.fintech_vpcs[each.value.vpc_name].id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = each.value.map_public_ip_on_launch
  tags                    = var.vpcs[each.value.vpc_name].private_subnet_tags
}