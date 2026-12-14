resource "aws_security_group" "FinTech_msk" {
  name   = "FinTech-kafka-service"
  vpc_id = var.vpc_id

  dynamic "ingress" {
    for_each = var.msk_ingress
    content {
      description = ingress.key
      from_port   = ingress.value.from_port
      to_port     = ingress.value.to_port
      protocol    = ingress.value.protocol
      cidr_blocks = ingress.value.cidr_blocks
    }
  }

  dynamic "egress" {
    for_each = var.msk_egress
    content {
      description = egress.key
      from_port   = egress.value.from_port
      to_port     = egress.value.to_port
      protocol    = egress.value.protocol
      cidr_blocks = egress.value.cidr_blocks
    }
  }

  tags = {
    Name = "FinTech-kafka-service"
  }
}

resource "aws_msk_cluster" "FinTech_msk" {
  cluster_name           = "FinTech-msk-cluster"
  kafka_version          = "4.2.x.kraft"
  number_of_broker_nodes = 3

  broker_node_group_info {
    instance_type   = "kafka.t3.small"
    client_subnets  = var.private_subnets
    security_groups = [aws_security_group.FinTech_msk.id]

    storage_info {
      ebs_storage_info {
        volume_size = 100
      }
    }
  }

  encryption_info {
    encryption_in_transit {
      client_broker = "TLS"
      in_cluster    = true
    }
  }

  tags = {
    Name = "FinTech-msk-cluster"
  }
}

