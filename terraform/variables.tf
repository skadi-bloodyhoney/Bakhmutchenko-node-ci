# Регіон AWS. За замовчуванням eu-north-1: безкоштовний план AWS для нових акаунтів
# прив'язаний до одного регіону (у методичці приклад — us-east-1).
variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "eu-north-1"
}

# AMI (образ ОС) для EC2 — Ubuntu Server від Canonical
variable "ami" {
  description = "AMI ID for the EC2 instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

# Назва ключа, створеного в AWS EC2 (Key Pairs)
variable "key_name" {
  description = "Name of the existing EC2 key pair"
  type        = string
}

# Шлях до приватного ключа (.pem) на машині, з якої підключаються по SSH
variable "private_key_path" {
  description = "Path to the private key file for SSH"
  type        = string
  default     = "~/devops-key.pem"
}
