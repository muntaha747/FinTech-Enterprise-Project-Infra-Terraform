output "workstation_instance_id" {
  value = aws_instance.workstation.id
}

output "workstation_private_ip" {
  value = aws_instance.workstation.private_ip
}

output "connect_command" {
  value = "aws ssm start-session --target ${aws_instance.workstation.id}"
}