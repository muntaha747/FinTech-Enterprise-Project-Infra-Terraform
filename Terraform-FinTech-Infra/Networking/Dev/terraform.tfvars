region = "us-east-1"

vpcs = {
  "Dev-Edge-VPC" = {
    cidr_block         = "10.130.0.0/16"
    enable_nat_gateway = false
    public_subnets = {
      "10.130.1.0/24" = "us-east-1a"
      "10.130.2.0/24" = "us-east-1b"
      "10.130.3.0/24" = "us-east-1c"
    }
    private_subnets = {
      "10.130.11.0/24" = "us-east-1a"
      "10.130.12.0/24" = "us-east-1b"
      "10.130.13.0/24" = "us-east-1c"
    }
    tags = { Environment = "Dev" }
  }


  "Dev-Apps-VPC" = {
    cidr_block         = "10.140.0.0/16"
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
      "10.140.11.0/24" = "us-east-1a"
      "10.140.12.0/24" = "us-east-1b"
      "10.140.13.0/24" = "us-east-1c"
      "10.140.21.0/24" = "us-east-1a"
      "10.140.22.0/24" = "us-east-1b"
      "10.140.23.0/24" = "us-east-1c"
    }
    tags = { Environment = "Dev" }
  }



  "Dev-Data-VPC" = {
    cidr_block          = "10.150.0.0/16"
    enable_nat_gateway  = false
    interface_endpoints = ["kms"]
    private_subnets = {
      "10.150.11.0/24" = "us-east-1a"
      "10.150.12.0/24" = "us-east-1b"
      "10.150.13.0/24" = "us-east-1c"
      "10.150.21.0/24" = "us-east-1a"
      "10.150.22.0/24" = "us-east-1b"
      "10.150.23.0/24" = "us-east-1c"
    }
    tags = { Environment = "Dev" }
  }



  "Dev-Ops-VPC" = {
    cidr_block         = "10.160.0.0/16"
    enable_nat_gateway = false
    internet_via_tgw   = true
    interface_endpoints = [
      "kms", "ecr.api", "ecr.dkr", "sts",
      "ssm", "ssmmessages", "ec2messages"
    ]
    private_subnets = {
      "10.160.11.0/24" = "us-east-1a"
      "10.160.12.0/24" = "us-east-1b"
      "10.160.13.0/24" = "us-east-1c"
    }
    tags = { Environment = "Dev" }
  }



  "Dev-Security-VPC" = {
    cidr_block          = "10.170.0.0/16"
    enable_nat_gateway  = true
    is_security_vpc     = true
    interface_endpoints = ["ssm", "ssmmessages", "ec2messages"]
    public_subnets = {
      "10.170.1.0/24" = "us-east-1a"
      "10.170.2.0/24" = "us-east-1b"
      "10.170.3.0/24" = "us-east-1c"
    }
    private_subnets = {
      "10.170.11.0/24" = "us-east-1a"
      "10.170.12.0/24" = "us-east-1b"
      "10.170.13.0/24" = "us-east-1c"
    }
    tags = { Environment = "Dev" }
  }
}
