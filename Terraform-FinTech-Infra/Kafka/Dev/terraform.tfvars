# terraform.tfvars: values for the Kafka (MSK) Dev stack

# CIDR allowed to reach Kafka on port 9094 (App VPC, where EKS pods run)
vpc_cidr = "10.140.0.0/16"

# Not used by main.tf (VPC and subnets come from local.networking).
# Set only so plan does not ask for them.
vpc_id          = "not-used"
private_subnets = []
