###############################S3 Endpoint ##################################

resource "aws_vpc_endpoint" "s3" {
  for_each          = var.vpcs
  vpc_id            = aws_vpc.fintech_vpcs[each.key].id
  service_name      = "com.amazonaws.${var.region}.s3"
  vpc_endpoint_type = "Gateway"
  tags              = { Name = "${each.key}-s3-endpoint" }
}

resource "aws_vpc_endpoint_route_table_association" "s3_private" {
  for_each        = local.private_rt_vpcs
  vpc_endpoint_id = aws_vpc_endpoint.s3[each.value.vpc_name].id
  route_table_id  = aws_route_table.private_rt[each.key].id
}

###############################Interface Endpoints ##################################
resource "aws_security_group" "endpoints" {
  for_each = var.vpcs
  name     = "${each.key}-endpoints-sg"
  vpc_id   = aws_vpc.fintech_vpcs[each.key].id
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [each.value.cidr_block]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = { Name = "${each.key}-endpoints-sg" }
}

resource "aws_vpc_endpoint" "interface" {
  for_each            = local.interface_endpoints
  vpc_id              = aws_vpc.fintech_vpcs[each.value.vpc_name].id
  service_name        = "com.amazonaws.${var.region}.${each.value.service}"
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = true
  subnet_ids          = local.endpoint_subnet_ids[each.value.vpc_name]
  security_group_ids  = [aws_security_group.endpoints[each.value.vpc_name].id]
  tags                = { Name = each.key }
}
