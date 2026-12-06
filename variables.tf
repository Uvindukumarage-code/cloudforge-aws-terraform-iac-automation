variable "aws_region" {
  description = "AWS region where resources will be created"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project prefix used for resource naming tags"
  type        = string
  default     = "CloudForge"
}

variable "instance_type" {
  description = "EC2 instance size (t2.micro / t3.micro are Free Tier eligible)"
  type        = string
  default     = "t3.micro"
}

variable "allowed_ssh_cidr" {
  description = "Authorized admin IP CIDR block for SSH access"
  type        = string
  default     = "203.0.113.10/32"
}