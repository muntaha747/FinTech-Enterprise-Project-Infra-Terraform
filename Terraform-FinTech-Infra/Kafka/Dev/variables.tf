variable "vpc_id" {
  description = "The name of the vpc"
  type        = string
}

variable "private_subnets" {
  description = "The Private subnets where you want tp provision kafka brokers"
  type        = list(string)
}

variable "region" {
  description = "region to be provisioned"
  type        = string
  default     = "us-east-1"
}


variable "msk_ingress" {
  description = "Ingress rules for the Kafka security group"
  type = map(object({
    from_port   = number
    to_port     = number
    protocol    = string
    cidr_blocks = list(string)
  }))
}

variable "msk_egress" {
  description = "Egress rules for the Kafka security group"
  type = map(object({
    from_port   = number
    to_port     = number
    protocol    = string
    cidr_blocks = list(string)
  }))
}
