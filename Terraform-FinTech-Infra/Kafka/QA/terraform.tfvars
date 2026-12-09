# terraform.tfvars: values for the Kafka (MSK) QA stack

# CIDR allowed to reach Kafka on port 9094 (App VPC, where EKS pods run)
vpc_cidr = "10.100.0.0/16"
