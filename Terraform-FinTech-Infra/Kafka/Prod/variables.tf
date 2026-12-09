variable "vpc_cidr" {
  description = "CIDR allowed to reach Kafka on port 9094 (App VPC)"
  type        = string
}

variable "region" {
  description = "region to be provisioned"
  type        = string
  default     = "us-east-1"
}
