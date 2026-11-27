terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# Security Group: SSH (22) для GitHub Actions і порт застосунку (3000)
resource "aws_security_group" "app_sg" {
  name        = "terraform-devops-sg"
  description = "Allow SSH and Node.js app port"

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Node.js app"
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "terraform-devops-sg"
  }
}

# EC2-інстанс, на який GitHub Actions деплоїть Docker-образ
resource "aws_instance" "app" {
  ami                    = var.ami
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.app_sg.id]

  # Встановлення Docker і Docker Compose під час першого запуску сервера
  user_data = <<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install -y docker.io docker-compose-v2
    systemctl enable --now docker
    usermod -aG docker ubuntu
    mkdir -p /home/ubuntu/nodeapp
    chown ubuntu:ubuntu /home/ubuntu/nodeapp
  EOF

  tags = {
    Name = "terraform-devops-lab"
  }
}
