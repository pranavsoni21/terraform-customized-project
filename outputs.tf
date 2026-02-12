output "public_ip" {
  description = "Public IP of ec2 instance"
  value = aws_instance.tcp-ec2.public_ip
}