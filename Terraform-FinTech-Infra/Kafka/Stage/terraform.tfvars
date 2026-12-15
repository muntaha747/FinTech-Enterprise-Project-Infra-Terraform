# terraform.tfvars: values for the Kafka (MSK) Stage stack

# Kafka TLS (9094) from the App VPC, where EKS pods run
msk_ingress = {
  kafka_tls = { from_port = 9094, to_port = 9094, protocol = "tcp", cidr_blocks = ["10.90.0.0/16"] }
}

msk_egress = {
  all = { from_port = 0, to_port = 0, protocol = "-1", cidr_blocks = ["0.0.0.0/0"] }
}
