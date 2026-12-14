resource "aws_eip" "nat" {
  for_each = local.nat_vpc
  domain   = "vpc"
  tags = {
    Name = "${each.key}-NAT-EIP"
  }
}

resource "aws_nat_gateway" "fintech_nat_gateway" {
    for_each = local.nat_vpc
    allocation_id = aws_eip.nat[each.key].id
    subnet_id = aws_subnet.public_subnet[each.value.subnet_key].id
    tags = {
        Name = "${each.key}-NAT"
    }
    depends_on = [aws_internet_gateway.fintech_internet_gateway]
}
