region = "us-east-1"

vpcs = {
  "QA-Edge-VPC" = {
    cidr_block         = "10.180.0.0/16"
    enable_nat_gateway = false
    public_subnets = {
      "10.180.1.0/24" = "us-east-1a"
      "10.180.2.0/24" = "us-east-1b"
      "10.180.3.0/24" = "us-east-1c"
    }
    private_subnets = {
      "10.180.11.0/24" = "us-east-1a"
      "10.180.12.0/24" = "us-east-1b"
      "10.180.13.0/24" = "us-east-1c"
    }
    tags = { Environment = "QA" }
  }

  "QA-Apps-VPC" = {
    cidr_block         = "10.190.0.0/16"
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
      "10.190.11.0/24" = "us-east-1a"
      "10.190.12.0/24" = "us-east-1b"
      "10.190.13.0/24" = "us-east-1c"
      "10.190.21.0/24" = "us-east-1a"
      "10.190.22.0/24" = "us-east-1b"
      "10.190.23.0/24" = "us-east-1c"
    }
    tags = { Environment = "QA" }
  }

  "QA-Data-VPC" = {
    cidr_block          = "10.200.0.0/16"
    enable_nat_gateway  = false
    interface_endpoints = ["kms"]
    private_subnets = {
      "10.200.11.0/24" = "us-east-1a"
      "10.200.12.0/24" = "us-east-1b"
      "10.200.13.0/24" = "us-east-1c"
      "10.200.21.0/24" = "us-east-1a"
      "10.200.22.0/24" = "us-east-1b"
      "10.200.23.0/24" = "us-east-1c"
    }
    tags = { Environment = "QA" }
  }

  "QA-Ops-VPC" = {
    cidr_block         = "10.210.0.0/16"
    enable_nat_gateway = false
    internet_via_tgw   = true
    interface_endpoints = [
      "kms", "ecr.api", "ecr.dkr", "sts",
      "ssm", "ssmmessages", "ec2messages"
    ]
    private_subnets = {
      "10.210.11.0/24" = "us-east-1a"
      "10.210.12.0/24" = "us-east-1b"
      "10.210.13.0/24" = "us-east-1c"
    }
    tags = { Environment = "QA" }
  }

  "QA-Security-VPC" = {
    cidr_block          = "10.220.0.0/16"
    enable_nat_gateway  = true
    is_security_vpc     = true
    interface_endpoints = ["ssm", "ssmmessages", "ec2messages"]
    public_subnets = {
      "10.220.1.0/24" = "us-east-1a"
      "10.220.2.0/24" = "us-east-1b"
      "10.220.3.0/24" = "us-east-1c"
    }
    private_subnets = {
      "10.220.11.0/24" = "us-east-1a"
      "10.220.12.0/24" = "us-east-1b"
      "10.220.13.0/24" = "us-east-1c"
    }
    tags = { Environment = "QA" }
  }
}
