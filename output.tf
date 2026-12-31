output "ec2_instance_id" {
  description = "The ID of the EC2 instance"
  value       = aws_instance.example.id
}

output "ec2_public_ip" {
  description = "The public IP address of the EC2 instance"
  value       = aws_instance.example.public_ip
}

output "ec2_instance_type" {
  description = "The EC2 instance type"
  value       = aws_instance.example.instance_type
}