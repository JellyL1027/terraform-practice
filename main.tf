provider "aws" {
  region  = "ap-northeast-1"  # 東京區
}

# ---------------------------
# Data block: 查詢最新的 Amazon Linux 2 AMI
# ---------------------------
data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

# ---------------------------
# Security Group: 允許 SSH
# ingress: 開放所有ip連缐
# egress: 開放對任何ip 連缐
# ---------------------------
resource "aws_security_group" "web_sg" {
  name        = "web-sg"

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# ---------------------------
# EC2 instance
# ---------------------------
resource "aws_instance" "web" {
  ami           = data.aws_ami.amazon_linux_2.id
  instance_type = "t3.micro"
  vpc_security_group_ids = [aws_security_group.web_sg.id]
  key_name               = "test key"

  tags = {
    Name = "web-server"
  }
}
