provider "aws" {
  region = "ap-south-1"
}

# Creating VPC
resource "aws_vpc" "athena" {
  cidr_block = var.athena_cidr
  tags = {
    Name = "Athena-VPC"
  }
}

# Creating Public Subnet
resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.athena.id
  cidr_block              = var.public_subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = true
  tags = {
    Name = "Public-Subnet for Athena-VPC"
  }
}

# Creating Internet Gateway
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.athena.id
  tags = {
    Name = "Athena-IGW"
  }
}

# Creating Route Table
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.athena.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
}

# Associating Route Table with Public Subnet
resource "aws_route_table_association" "public_rt_assoc" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

# Creating Security Group for Netflix Instance
resource "aws_security_group" "netflix_sg" {
  name        = "netflix-sg"
  description = "Security group for Netflix instance"
  vpc_id      = aws_vpc.athena.id
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "Netflix-SG"
  }
}

#  Creating Netflix EC2 Instance
resource "aws_instance" "netflix" {
  ami                    = var.ami
  instance_type          = var.instance_type
  availability_zone      = var.availability_zone
  subnet_id              = aws_subnet.public_subnet.id
  vpc_security_group_ids = [aws_security_group.netflix_sg.id]
  user_data              = file("netflix.sh")
  tags = {
    Name = "Netflix-Instance"
  }
}

# Creating Elastic IP for Netflix Instance
resource "aws_eip" "netflix_eip" {
  instance   = aws_instance.netflix.id
  domain     = "vpc"
  depends_on = [aws_internet_gateway.igw]
}



