region = "us-east-1"

vpcs = {
  "Stage-Edge-VPC" = {
    cidr_block         = "10.80.0.0/16"
    enable_nat_gateway = false
    public_subnets = {
      "10.80.1.0/24" = "us-east-1a"
      "10.80.2.0/24" = "us-east-1b"
      "10.80.3.0/24" = "us-east-1c"
    }
    private_subnets = {
      "10.80.11.0/24" = "us-east-1a"
      "10.80.12.0/24" = "us-east-1b"
      "10.80.13.0/24" = "us-east-1c"
    }
    tags = { Environment = "Stage" }
  }

  "Stage-Apps-VPC" = {
    cidr_block         = "10.90.0.0/16"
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
      "10.90.11.0/24" = "us-east-1a"
      "10.90.12.0/24" = "us-east-1b"
      "10.90.13.0/24" = "us-east-1c"
      "10.90.21.0/24" = "us-east-1a"
      "10.90.22.0/24" = "us-east-1b"
      "10.90.23.0/24" = "us-east-1c"
    }
    tags = { Environment = "Stage" }
  }

  "Stage-Data-VPC" = {
    cidr_block          = "10.100.0.0/16"
    enable_nat_gateway  = false
    interface_endpoints = ["kms"]
    private_subnets = {
      "10.100.11.0/24" = "us-east-1a"
      "10.100.12.0/24" = "us-east-1b"
      "10.100.13.0/24" = "us-east-1c"
      "10.100.21.0/24" = "us-east-1a"
      "10.100.22.0/24" = "us-east-1b"
      "10.100.23.0/24" = "us-east-1c"
    }
    tags = { Environment = "Stage" }
  }

  "Stage-Ops-VPC" = {
    cidr_block         = "10.110.0.0/16"
    enable_nat_gateway = false
    internet_via_tgw   = true
    interface_endpoints = [
      "kms", "ecr.api", "ecr.dkr", "sts",
      "ssm", "ssmmessages", "ec2messages"
    ]
    private_subnets = {
      "10.110.11.0/24" = "us-east-1a"
      "10.110.12.0/24" = "us-east-1b"
      "10.110.13.0/24" = "us-east-1c"
    }
    tags = { Environment = "Stage" }
  }

  "Stage-Security-VPC" = {
    cidr_block          = "10.120.0.0/16"
    enable_nat_gateway  = true
    is_security_vpc     = true
    interface_endpoints = ["ssm", "ssmmessages", "ec2messages"]
    public_subnets = {
      "10.120.1.0/24" = "us-east-1a"
      "10.120.2.0/24" = "us-east-1b"
      "10.120.3.0/24" = "us-east-1c"
    }
    private_subnets = {
      "10.120.11.0/24" = "us-east-1a"
      "10.120.12.0/24" = "us-east-1b"
      "10.120.13.0/24" = "us-east-1c"
    }
    tags = { Environment = "Stage" }
  }
}
