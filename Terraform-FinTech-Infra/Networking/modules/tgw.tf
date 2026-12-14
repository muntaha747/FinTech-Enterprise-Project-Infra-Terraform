# 1. Transit Gateway
resource "aws_ec2_transit_gateway" "this" {
  description                     = "FinTech TGW"
  amazon_side_asn                 = 64512
  default_route_table_association = "disable"
  default_route_table_propagation = "disable"
  dns_support                     = "enable"
  vpn_ecmp_support                = "enable"

  tags = { Name = "FinTech-TGW" }
}

# 2. Attach every VPC to the TGW
resource "aws_ec2_transit_gateway_vpc_attachment" "this" {
  for_each = var.vpcs

  transit_gateway_id     = aws_ec2_transit_gateway.this.id
  vpc_id                 = aws_vpc.fintech_vpcs[each.key].id
  subnet_ids             = local.endpoint_subnet_ids[each.key]
  appliance_mode_support = each.value.is_security_vpc ? "enable" : "disable"

  transit_gateway_default_route_table_association = false
  transit_gateway_default_route_table_propagation = false

  tags = { Name = "${each.key}-TGW-attachment" }
}

# 3. One TGW route table
resource "aws_ec2_transit_gateway_route_table" "main" {
  transit_gateway_id = aws_ec2_transit_gateway.this.id
  tags               = { Name = "FinTech-TGW-RT" }
}

# 4. Associate every VPC with this table
resource "aws_ec2_transit_gateway_route_table_association" "this" {
  for_each = var.vpcs

  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.this[each.key].id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.main.id
}

# 5. Each VPC propagates its CIDR (east-west goes direct)
resource "aws_ec2_transit_gateway_route_table_propagation" "this" {
  for_each = var.vpcs

  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.this[each.key].id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.main.id
}

# 6. Internet traffic goes to the Security VPC (north-south)
resource "aws_ec2_transit_gateway_route" "default_to_security" {
  destination_cidr_block         = "0.0.0.0/0"
  transit_gateway_attachment_id  = aws_ec2_transit_gateway_vpc_attachment.this[one([for name, vpc in var.vpcs : name if vpc.is_security_vpc])].id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.main.id
}


resource "aws_route" "private_to_tgw" {
  for_each               = local.private_rt_vpcs
  route_table_id         = aws_route_table.private_rt[each.key].id
  destination_cidr_block = var.vpcs[each.value.vpc_name].internet_via_tgw ? "0.0.0.0/0" : "10.0.0.0/8"
  transit_gateway_id     = aws_ec2_transit_gateway.this.id
  depends_on             = [aws_ec2_transit_gateway_vpc_attachment.this]
}

resource "aws_route" "public_to_tgw" {
  for_each = local.public_rt_vpcs

  route_table_id         = aws_route_table.public_rt[each.key].id
  destination_cidr_block = "10.0.0.0/8"
  transit_gateway_id     = aws_ec2_transit_gateway.this.id

  depends_on = [aws_ec2_transit_gateway_vpc_attachment.this]
}
