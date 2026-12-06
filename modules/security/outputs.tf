output "public_web_sg_id" {
  value = aws_security_group.public_web_sg.id
}

output "private_internal_sg_id" {
  value = aws_security_group.private_internal_sg.id
}