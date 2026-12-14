output "vpc_ids" {
  value = module.networking.vpc_ids
}

output "vpc_cidr_blocks" {
  value = module.networking.vpc_cidr_blocks
}

output "private_subnet_ids" {
  value = module.networking.private_subnet_ids
}

output "public_subnet_ids" {
  value = module.networking.public_subnet_ids
}

output "tgw_id" {
  value = module.networking.tgw_id
}
