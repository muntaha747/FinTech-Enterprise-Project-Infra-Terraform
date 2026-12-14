locals {

  private_subnets = merge([
    for vpc_name, vpc_config in var.vpcs : {
      for cidr, az in vpc_config.private_subnets :
      "${vpc_name}-Private-Subnet-${cidr}" => {
        vpc_name                = vpc_name
        cidr                    = cidr
        az                      = az
        map_public_ip_on_launch = false
      }
    }
  ]...)

  public_subnets = merge([
    for vpc_name, vpc_config in var.vpcs : {
      for cidr, az in vpc_config.public_subnets :
      "${vpc_name}-Public-Subnet-${cidr}" => {
        vpc_name                = vpc_name
        cidr                    = cidr
        az                      = az
        map_public_ip_on_launch = true
      }
    }
  ]...)

  igw_vpcs = {
    for vpc_name_key, vpc_config_value in var.vpcs : vpc_name_key => vpc_config_value
    if length(vpc_config_value.public_subnets) > 0
  }

  nat_vpc = merge([
    for vpc, vpc_config in var.vpcs : {
      for cidr, az in vpc_config.public_subnets :
      "${vpc}-${az}" => {
        vpc        = vpc
        az         = az
        cidr       = cidr
        subnet_key = "${vpc}-Public-Subnet-${cidr}"
      }
    } if vpc_config.enable_nat_gateway == true
  ]...)

  public_rt_vpcs = {
    for vpc, vpc_config in var.vpcs : vpc => vpc_config
    if length(vpc_config.public_subnets) > 0
  }

  private_rt_vpcs = merge([
    for vpc, vpc_config in var.vpcs : {
      for az in distinct(values(vpc_config.private_subnets)) :
      "${vpc}-${az}" => {
        vpc_name = vpc
        az       = az
      }
    }
  ]...)

  interface_endpoints = merge([
    for vpc_name, vpc_config in var.vpcs : {
      for service in vpc_config.interface_endpoints :
      "${vpc_name}-${service}" => {
        vpc_name = vpc_name
        service  = service
      }
    }
  ]...)

  endpoint_subnet_ids = {
    for vpc_name, vpc_config in var.vpcs :
    vpc_name => [
      for az in distinct(values(vpc_config.private_subnets)) :
      [
        for key, subnet in local.private_subnets :
        aws_subnet.private_subnet[key].id
        if subnet.vpc_name == vpc_name && subnet.az == az
      ][0]
    ]
  }

}