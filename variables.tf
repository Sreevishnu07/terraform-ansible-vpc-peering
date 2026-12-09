variable "aws_region" {
  type        = string
  description = "AWS Region for both VPCs and both EC2 instances."
  default     = "ap-south-1"
}
variable "availability_zone" {
  type        = string
  description = "One AZ used by both public subnets and both EC2 instances."
  default     = "ap-south-1a"
}
variable "control_vpc_cidr" {
  type        = string
  description = "CIDR block for the Ansible control VPC."
  default     = "10.40.0.0/16"
}
variable "managed_vpc_cidr" {
  type        = string
  description = "Non-overlapping CIDR block for the managed-node VPC."
  default     = "10.50.0.0/16"
}
variable "control_public_subnet_cidr" {
  type        = string
  description = "Public subnet hosting the Ansible control node."
  default     = "10.40.1.0/24"
}
variable "managed_public_subnet_cidr" {
  type        = string
  description = "Public subnet hosting the managed node."
  default     = "10.50.1.0/24"
}
variable "control_private_ip" {
  type        = string
  description = "private IPv4 address of the Ansible control node."
  default     = "10.40.1.10"
}
variable "managed_private_ip" {
  type        = string
  description = "private IPv4 address of the managed node."
  default     = "10.50.1.10"
}
variable "instance_type" {
  type        = string
  description = "ec2 instance type"
  default     = "t3.micro"
}
variable "volume_size" {
  type        = number
  description = "root-volume-size"
  default     = 8

  validation {
    condition     = var.volume_size >= 8 && var.volume_size <= 30 && var.volume_size == floor(var.volume_size)
    error_message = "For this compact lab, volume_size must be between 8 and 30 GiB."
  }
}
variable "admin_cidr" {
  type        = string
  description = "admin cidr for ssh"
}
variable "key_name" {
  type        = string
  description = "Name of the EC2 key pair used"
}
variable "public_key_path" {
  type        = string
  description = "Local public key path"
}