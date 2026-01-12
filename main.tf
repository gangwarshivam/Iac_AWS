provider "aws" {
  region = "ap-south-1"
}

data "aws_security_group" "sg-group" {
    filter {
        name   = "group-name"
        values = ["default"]
    }
  
}

resource "aws_instance" "example" {
  ami           = "ami-0ced6a024bb18ff2e" # Amazon Linux 2 AMI (HVM), SSD Volume Type
  instance_type = "t3.micro"
  vpc_security_group_ids = [data.aws_security_group.sg-group.id]

  tags = {
    Name = "EC2Instance"
  }
}
