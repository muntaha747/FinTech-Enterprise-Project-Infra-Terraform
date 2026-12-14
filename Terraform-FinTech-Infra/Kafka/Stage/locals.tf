# Reads the VPC and subnets from the Networking Dev state.
# Copy bucket / key / region from EKS/Dev/locals.tf
data "terraform_remote_state" "networking" {
  backend = "s3"
  config = {
    bucket = "fintech-remote-backed-statefiles"
    key    = "networking/env/stage/networking.tfstate"
    region = "us-east-1"
  }
}

locals {
  networking = data.terraform_remote_state.networking.outputs
}