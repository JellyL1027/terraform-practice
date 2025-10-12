## Terraform 設定重點

### 1. AWS Provider
```hcl
provider "aws" {
  region  = var.aws_region
}
```

### 2. 取得最新的 Amazon Linux 2 AMI
```hcl
data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}
```

### 3. 建立Securiry Group
```hcl
resource "aws_security_group" "web_sg" {
  name = "web-sg"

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

```
### 4. 建立 Key Pair 實例
```hcl
resource "aws_key_pair" "my_key" {
  key_name = "my-key"
  public_key = file(var.public_key_path)
}
```

### 5. 建立 EC2 實例
```hcl
resource "aws_instance" "web" {
  ami                    = data.aws_ami.amazon_linux_2.id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.web_sg.id]
  key_name               = aws_key_pair.my_key.key_name

  tags = {
    Name = "web-server"
  }
}
```
