# provider "aws" {
#     region = "us-east-1"
# }

# # resource "aws_iam_user" "example" {
# #     count = length(var.names)
# #     name = var.names[count.index]
# # }


# # variable "names" {
# #     description = "name of the iam user"
# #     type = list(string)
# #     default = ["devops", "sre", "platform"]
# # }


# # resource "aws_iam_user" "example" {
# #     for_each = var.names
# #     name = each.value
# # }


# # variable "names" {
# #     description = "name of the iam user"
# #     type = set(string)
# #     default = ["devops", "sre", "platform"]
# # }



# # variable "names" {
# #     type = map(string)
# #     default = {
# #         user1 = "devops"
# #         user2 = "sre"
# #         user3 = "platform"
# #     }
# # }



# # locals {
# #     name_list = [for name, v in var.names : v] 
# #     }



# # resource "aws_iam_user" "iam_resources" {
# #     for_each = toset(local.name_list)
# #     name = each.value
# # }


# variable "vpcs" {
#     description = "vpcs are default"
#     type = string
# }

# variable "private_subnet" {
#     description = "this is the subnet and private subnet"
#     type = string
# }

# locals {
#     private_subnets = 
# }