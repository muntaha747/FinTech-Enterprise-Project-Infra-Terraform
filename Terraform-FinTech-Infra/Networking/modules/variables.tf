variable "vpcs" {
  type = map(object({
    cidr_block           = string
    enable_dns_support   = optional(bool, true)
    enable_dns_hostnames = optional(bool, true)
    instance_tenancy     = optional(string, "default")
    tags                 = optional(map(string), {})
    private_subnets      = map(string)
    public_subnets       = optional(map(string), {})
    enable_nat_gateway   = optional(bool, false)
    interface_endpoints  = optional(list(string), [])
    is_security_vpc      = optional(bool, false)
    internet_via_tgw     = optional(bool, false)
    private_subnet_tags  = optional(map(string), {})
  }))
}

variable "region" {
  type = string
}