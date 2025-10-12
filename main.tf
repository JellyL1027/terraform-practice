# ---------------------------
# Variables
# ---------------------------
variable "aws_region" {
  description = "AWS 區域"
  type        = string
  default     = "ap-northeast-1"
}

variable "instance_type" {
  description = "EC2 規格"
  type        = string
  default     = "t3.micro"
}

variable "public_key_path" {
  description = "本機公鑰路徑"
  type        = string
  default     = "C:/Users/jelly/.ssh/id_ed25519.pub"
}

provider "aws" {
  region  = var.aws_region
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
# Key Pair
# ---------------------------
resource "aws_key_pair" "my_key" {
  key_name = "my-key"
  public_key = file(var.public_key_path)
}

# ---------------------------
# EC2 instance
# ---------------------------
resource "aws_instance" "web" {
  ami           = data.aws_ami.amazon_linux_2.id
  instance_type = var.instance_type
  vpc_security_group_ids = [aws_security_group.web_sg.id]
  key_name               = aws_key_pair.my_key.key_name

  tags = {
    Name = "web-server"
  }
}

output "instance_public_ip" {
  value       = aws_instance.web.public_ip
}
output "ssh_command" {
  value       = "ssh ec2-user@${aws_instance.web.public_ip}"
}