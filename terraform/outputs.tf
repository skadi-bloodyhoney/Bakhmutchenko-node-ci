# Публічна IP-адреса створеного EC2 (значення для секрету EC2_HOST)
output "instance_ip" {
  value = aws_instance.app.public_ip
}

output "instance_id" {
  value = aws_instance.app.id
}

output "ssh_command" {
  value = "ssh -i ${var.private_key_path} ubuntu@${aws_instance.app.public_ip}"
}
