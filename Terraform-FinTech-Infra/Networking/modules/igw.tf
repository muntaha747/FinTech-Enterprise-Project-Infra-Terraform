############################ Internet Gateway #############################
resource "aws_internet_gateway" "fintech_internet_gateway" {
    for_each = local.igw_vpcs
    vpc_id = aws_vpc.fintech_vpcs[each.key].id
}