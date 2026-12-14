output "vpc_ids" {
  description = "VPC ID per VPC"
  value       = { for name, vpc in aws_vpc.fintech_vpcs : name => vpc.id }
}

output "vpc_cidr_blocks" {
  description = "CIDR block per VPC"
  value       = { for name, vpc in aws_vpc.fintech_vpcs : name => vpc.cidr_block }
}

output "private_subnet_ids" {
  description = "Private subnet IDs per VPC"
  value = {
    for vpc_name in keys(var.vpcs) : vpc_name => [
      for key, subnet in local.private_subnets :
      aws_subnet.private_subnet[key].id if subnet.vpc_name == vpc_name
    ]
  }
}

output "public_subnet_ids" {
  description = "Public subnet IDs per VPC"
  value = {
    for vpc_name in keys(var.vpcs) : vpc_name => [
      for key, subnet in local.public_subnets :
      aws_subnet.public_subnet[key].id if subnet.vpc_name == vpc_name
    ]
  }
}

output "tgw_id" {
  description = "Transit Gateway ID"
  value       = aws_ec2_transit_gateway.this.id
}
