variable "region" {
    default = "us-east-1"
}


variable "region" {
  type    = string
  default = "us-east-1"
}

variable "env" {
  type    = string
  default = "Dev"
}


variable "instance_type" {
  type    = string
  default = "t3.xlarge"
}

variable "subnet_cidr" {
  description = "Ops VPC private subnet to place the workstation in"
  type        = string
  default     = "10.160.11.0/24"
}

variable "apps_vpc_cidr" {
  description = "Apps VPC (EKS) CIDR the workstation needs to reach"
  type        = string
  default     = "10.140.0.0/16"
}