# AWS Region where the resources will be created
variable "aws_region" {
  description = "The AWS region to create resources in."
  type        = string
  default     = "us-east-1"
}

# The EC2 instance type for your servers
variable "instance_type" {
  description = "The EC2 instance type to use."
  type        = string
  default     = "t2.micro"
}

# Your SSH key pair name
variable "key_name" {
  description = "The name of the SSH key pair to use."
  type        = string
}

# Path to your SSH private key file
variable "private_key_path" {
  description = "Path to the SSH private key file."
  type        = string
}

# Your public IP address for secure access
variable "my_ip" {
  description = "Your public IP address for SSH and web access."
  type        = string
}