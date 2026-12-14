module "msk_cluster" {
  source          = "../modules"
  vpc_id          = local.networking.vpc_ids["FinTech-Database-Stage"]
  msk_ingress     = var.msk_ingress
  msk_egress      = var.msk_egress
  private_subnets = slice(local.networking.private_subnet_ids["FinTech-Database-Stage"], 0, 3)
}
