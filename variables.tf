variable "vpc_cidr_block" {
  description = "CIDR block for VPC"
}

variable "public_subnet_cidr_block" {
  description = "CIDR block for public subnet"
}

variable "public_subnet_availability_zone" {
  description = "Availability zone of public subnet"
}

variable "ami-id" {
  description = "AMI id for ec2 instance"
}

variable "instance_type" {
  description = "Type of ec2 instance"
}