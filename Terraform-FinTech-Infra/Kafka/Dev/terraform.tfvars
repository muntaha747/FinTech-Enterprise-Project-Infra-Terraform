# terraform.tfvars: values for the Kafka (MSK) Dev stack

# CIDR allowed to reach Kafka on port 9094 (App VPC, where EKS pods run)
msk_ingress = { kafka_tls = { from_port = 9094, to_port = 9094, protocol = "tcp", cidr_blocks = ["10.140.0.0/16"] } }
msk_egress = {
  all = { from_port = 0, to_port = 0, protocol = "-1", cidr_blocks = ["0.0.0.0/0"] }
}
# Not used by main.tf (VPC and subnets come from local.networking).
# Set only so plan does not ask for them.
vpc_id          = "not-used"
private_subnets = []
