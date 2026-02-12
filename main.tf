# AWS VPC
resource "aws_vpc" "tcp-vpc" {
  cidr_block = var.vpc_cidr_block
  tags = {
    Name = "tcp-vpc"
  }
}


# AWS public subnet
resource "aws_subnet" "tcp-sub" {
  vpc_id = aws_vpc.tcp-vpc.id
  cidr_block = var.public_subnet_cidr_block
  availability_zone = var.public_subnet_availability_zone
  map_public_ip_on_launch = "true"
  tags = {
    Name = "tcp-sub"
  }
}


# AWS Internet gateway
resource "aws_internet_gateway" "tcp-gw" {
  vpc_id = aws_vpc.tcp-vpc.id

  tags = {
    Name = "tcp-gw"
  }
}

# AWS route table
resource "aws_route_table" "tcp-rt" {
  vpc_id = aws_vpc.tcp-vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.tcp-gw.id
  }

  tags = {
    Name = "tcp-rt"
  }
}

# AWS route table association
resource "aws_route_table_association" "tcp-rta" {
  route_table_id = aws_route_table.tcp-rt.id
  subnet_id = aws_subnet.tcp-sub.id
}

# AWS Security group
resource "aws_security_group" "tcp-sg" {
  name = "tcp-sg"
  vpc_id = aws_vpc.tcp-vpc.id

  ingress {
    description = "Opening HTTP for everyone"
    to_port = 80
    from_port = 80
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Opening SSH for everyone"
    to_port = 22
    from_port = 22
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Outbound rule allows traffic to everyone"
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "tcp-sg"
  }
}

# AWS key pair
resource "aws_key_pair" "tcp-kp" {
  key_name = "tcp-kp"
  public_key = file("id_rsa.pub")
}

# AWS EC2 instance
resource "aws_instance" "tcp-ec2" {
  ami           = var.ami-id
  instance_type = var.instance_type
  key_name = aws_key_pair.tcp-kp.key_name
  vpc_security_group_ids = [aws_security_group.tcp-sg.id]
  subnet_id = aws_subnet.tcp-sub.id

  tags = {
    Name = "tcp-ec2"
  }

  connection {
    type = "ssh"
    user = "ubuntu"
    private_key = file("id_rsa")
    host = self.public_ip
  }

  provisioner "file" {
    source = "app.py"
    destination = "/home/ubuntu/app.py"
  }

  provisioner "remote-exec" {
    inline = [
      "echo 'Hello from the remote instance.'",
      "sudo apt update -y",
      "sudo apt-get install -y python3-pip",
      "cd /home/ubuntu",
      "sudo apt install python3-flask -y",
      "sudo python3 app.py"
    ]
  }

}

