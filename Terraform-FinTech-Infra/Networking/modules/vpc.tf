resource "aws_vpc" "fintech_vpcs" {
  for_each             = var.vpcs
  cidr_block           = each.value.cidr_block
  enable_dns_support   = each.value.enable_dns_support
  enable_dns_hostnames = each.value.enable_dns_hostnames
  instance_tenancy     = each.value.instance_tenancy
  tags                 = merge(each.value.tags, { Name = each.key })
}