# variable "nz_national_parks" {
#     default = ["Tongariro", "Fiordland", "Abel Tasman"]
# }
# locals {
#         park_messages = [for park in var.nz_national_parks : "${park} National Park is a must-visit in New Zealand."] 
#     }

# output "nz_national_parks" {
#     value = local.park_messages
# }



# variable "nz_cities" {
#     default = ["Auckland", "Wellington", "Christchurch"]
# }

# locals {
#     city_details = 

# # }

# provider "aws" {
#     region = "us-east-1"
# }

# variable "instances" {
#     type = map(string)
#     default = {
#         a1 = "t2.micro"
#         a2 = "t3.micro"
#         a3 = "t2.medium"
#     }
# }


# resource "aws_instance" "instance_type" {
#     for_each = var.instances
#     ami = "ami-077b05da33b42e8ba"
#     instance_type = each.value
#     tags = {
#         Name = "${each.key}-Muntaha"
#     }
# }


# instance_type = {
#     a2 = {
#         instance_type = "t2.micro"
#         ami = ""
#         disk_size = "" }

#     a3 = {
#         nstance_type = "t2.micro"
#         ami = ""
#         disk_size = "t3.micro"
# }
# }


# variable "servers" {
#   default = ["web", "api", "db"]
# }

# locals {
#     instances = [for value in var.servers : "-${value}" ]
# }

# # resource "aws_instance" "my-ins" {
# #     for_each = local.instances
# #     instance_type = each.value
# # }

# output "instance_type" {
#     value = local.instances
# }

############ This example is the map(string) example #################

# variable "instances" {
#     type = map(string)
#     default = {
#         web = "t2.micro"
#         api = "t3.micro"
#         db = "t2.medium"
#     }
# }

# locals {
#     servers = [ for key, value in var.instances : "${key} uses ${value}" ]
# }

# output "servers_type" {
#     value = local.servers
# }

############ This example is the map(object) example for simple one for loop #################

# variable "instances" {
#     type = map(object({
#         ami = string
#         instance_type = string
#         public_ip = bool
#     }))
#     default = {
#         app = { ami = "ami-11", instance_type = "t2.micro", public_ip = true }
#         cache = { ami = "ami-222", instance_type = "t2.micro", public_ip = false}
#     }
# }

# locals {
#     servers = [ for key, value in var.instances : "${key} uses ${value.ami} and run on the instance type ${value.instance_type} with public ip ${value.public_ip}"]
# }
# output "servers_config" {
#     value = local.servers
# }

############ This example is the map(object) example for simple two for loop #################

# variable "regions" {
#     type = list(string)
#     default = ["us-east-1", "us-east-2"]

# }

# variable "buckets" {
#     type = list(string)
#     default = ["logs", "backup", "data"]
# }

# locals {
#     items = flatten ([ for region in var.regions : [ for bucket in var.buckets : "${region}-${bucket}" ]])
# }

# output "items" {
#     value = local.items
# }
