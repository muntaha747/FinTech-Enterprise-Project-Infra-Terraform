variable "vpc_id" {
  description = "The name of the vpc"
  type        = string
}

variable "private_subnets" {
  description = "The Private subnets where you want tp provision kafka brokers"
  type        = list(string)
}

variable "vpc_cidr" {
  description = "VPC CIDR allowed to reach Kafka on port 9094"
  type        = string
}

variable "region" {
  description = "region to be provisioned"
  type        = string
  default     = "us-east-1"
}
