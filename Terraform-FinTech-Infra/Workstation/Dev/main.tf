data "aws_vpc" "ops" {
    tags = { Name = "${var.env}-Ops-VPC"}
}

data "aws_subnet" "ops_private" {
    vpc_id = data.aws_vpc.ops.id
    cidr_block = var.subnet_cidr
}

data "aws_ssm_parameter" "al2023_ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}


resource "aws_security_group" "workstation" {
  name        = "${var.env}-ops-workstation-sg"
  description = "Ops workstation: no inbound, outbound HTTPS/HTTP/DNS only"
  vpc_id      = data.aws_vpc.ops.id
  egress {
        description = "HTTPS to AWS APIs, tool downloads (via Security VPC NAT) and dashboards"
        from_port   = 443
        to_port     = 443
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

  egress {
        description = "HTTP to internal dashboards in the Apps VPC"
        from_port   = 80
        to_port     = 80
        protocol    = "tcp"
        cidr_blocks = [var.apps_vpc_cidr]
    }
  egress {
        description = "DNS"
        from_port   = 53
        to_port     = 53
        protocol    = "udp"
        cidr_blocks = [data.aws_vpc.ops.cidr_block]
    }
  tags = { Name = "${var.env}-ops-workstation-sg" }
}

resource "aws_instance" "workstation" {
  ami                         = data.aws_ssm_parameter.al2023_ami.value
  instance_type               = var.instance_type
  subnet_id                   = data.aws_subnet.ops_private.id
  vpc_security_group_ids      = [aws_security_group.workstation.id]
  iam_instance_profile        = aws_iam_instance_profile.workstation.name
  associate_public_ip_address = false
  user_data                   = file("${path.module}/install.sh")

  metadata_options {
   
    http_tokens = "required" # IMDSv2 only
  }

  root_block_device {
    volume_size = 100
    volume_type = "gp3"
    encrypted   = true
  }
}