output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.addressbook.id
}

output "instance_public_ip" {
  description = "Public IP of the EC2 instance"
  value       = aws_instance.addressbook.public_ip
}

output "ssh_command" {
  description = "SSH command to connect to the instance"
  value       = "ssh -i <path-to-your-private-key> ec2-user@${aws_instance.addressbook.public_ip}"
}
