region = "us-east-1"

vpcs = {
  "Prod-Edge-VPC" = {
    cidr_block         = "10.30.0.0/16"
    enable_nat_gateway = false
    public_subnets = {
      "10.30.1.0/24" = "us-east-1a"
      "10.30.2.0/24" = "us-east-1b"
      "10.30.3.0/24" = "us-east-1c"
    }
    private_subnets = {
      "10.30.11.0/24" = "us-east-1a"
      "10.30.12.0/24" = "us-east-1b"
      "10.30.13.0/24" = "us-east-1c"
    }
    tags = { Environment = "Prod" }
  }

  "Prod-Apps-VPC" = {
    cidr_block         = "10.40.0.0/16"
    enable_nat_gateway = false
    internet_via_tgw   = true
    private_subnet_tags = {
      "kubernetes.io/role/internal-elb" = "1"
    }
    interface_endpoints = [
      "ecr.api", "ecr.dkr", "secretsmanager", "kms", "sts",
      "ssm", "ssmmessages", "ec2messages"
    ]
    private_subnets = {
      "10.40.11.0/24" = "us-east-1a"
      "10.40.12.0/24" = "us-east-1b"
      "10.40.13.0/24" = "us-east-1c"
      "10.40.21.0/24" = "us-east-1a"
      "10.40.22.0/24" = "us-east-1b"
      "10.40.23.0/24" = "us-east-1c"
    }
    tags = { Environment = "Prod" }
  }

  "Prod-Data-VPC" = {
    cidr_block          = "10.50.0.0/16"
    enable_nat_gateway  = false
    interface_endpoints = ["kms"]
    private_subnets = {
      "10.50.11.0/24" = "us-east-1a"
      "10.50.12.0/24" = "us-east-1b"
      "10.50.13.0/24" = "us-east-1c"
      "10.50.21.0/24" = "us-east-1a"
      "10.50.22.0/24" = "us-east-1b"
      "10.50.23.0/24" = "us-east-1c"
    }
    tags = { Environment = "Prod" }
  }

  "Prod-Ops-VPC" = {
    cidr_block         = "10.60.0.0/16"
    enable_nat_gateway = false
    internet_via_tgw   = true
    interface_endpoints = [
      "kms", "ecr.api", "ecr.dkr", "sts",
      "ssm", "ssmmessages", "ec2messages"
    ]
    private_subnets = {
      "10.60.11.0/24" = "us-east-1a"
      "10.60.12.0/24" = "us-east-1b"
      "10.60.13.0/24" = "us-east-1c"
    }
    tags = { Environment = "Prod" }
  }

  "Prod-Security-VPC" = {
    cidr_block          = "10.70.0.0/16"
    enable_nat_gateway  = true
    is_security_vpc     = true
    interface_endpoints = ["ssm", "ssmmessages", "ec2messages"]
    public_subnets = {
      "10.70.1.0/24" = "us-east-1a"
      "10.70.2.0/24" = "us-east-1b"
      "10.70.3.0/24" = "us-east-1c"
    }
    private_subnets = {
      "10.70.11.0/24" = "us-east-1a"
      "10.70.12.0/24" = "us-east-1b"
      "10.70.13.0/24" = "us-east-1c"
    }
    tags = { Environment = "Prod" }
  }
}
