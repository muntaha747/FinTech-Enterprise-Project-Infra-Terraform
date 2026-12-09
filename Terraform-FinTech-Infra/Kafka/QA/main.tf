module "msk_cluster" {
  source          = "../modules"
  vpc_id          = local.networking.vpc_ids["FinTech-Database-QA"]
  vpc_cidr        = var.vpc_cidr
  private_subnets = slice(local.networking.private_subnet_ids["FinTech-Database-QA"], 0, 3)
}