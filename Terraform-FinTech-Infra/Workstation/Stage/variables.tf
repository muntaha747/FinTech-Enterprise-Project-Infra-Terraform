variable "region" {
  type    = string
  default = "us-east-1"
}

variable "env" {
  type    = string
  default = "Stage"
}

variable "instance_type" {
  type    = string
  default = "t3.xlarge"
}

variable "subnet_cidr" {
  description = "Ops VPC private subnet to place the workstation in"
  type        = string
  default     = "10.110.11.0/24"
}

variable "apps_vpc_cidr" {
  description = "Apps VPC (EKS) CIDR the workstation needs to reach"
  type        = string
  default     = "10.90.0.0/16"
}
