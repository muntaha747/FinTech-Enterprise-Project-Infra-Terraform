module "networking" {
  source = "../modules/"
  region = var.region
  vpcs   = var.vpcs
}