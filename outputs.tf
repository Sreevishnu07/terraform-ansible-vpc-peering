output "control_vpc_id" {
  description = "VPC containing the Ansible control node."
  value       = aws_vpc.control.id
}

output "managed_vpc_id" {
  description = "VPC containing the single managed node."
  value       = aws_vpc.managed.id
}

output "vpc_peering_connection_id" {
  description = "Active same-Region VPC peering connection."
  value       = aws_vpc_peering_connection.control_to_managed.id
}

output "availability_zone" {
  description = "Availability Zone shared by all four subnets and both instances."
  value       = var.availability_zone
}

output "control_instance_id" {
  value = aws_instance.control.id
}

output "managed_instance_id" {
  value = aws_instance.managed.id
}

output "control_private_ip" {
  value = aws_instance.control.private_ip
}

output "managed_private_ip" {
  value = aws_instance.managed.private_ip
}

output "control_public_ip" {
  value       = aws_instance.control.public_ip
}

output "managed_public_ip" {
  value       = aws_instance.managed.public_ip
}

output "control_public_route_table_id" {
  value = aws_route_table.control_public_rt.id
}

output "managed_public_route_table_id" {
  value = aws_route_table.managed_public_rt.id
}

output "ansible_inventory_entry" {
  description = "Inventory host line to be used later on the control node."
  value       = "managed1 ansible_host=${aws_instance.managed.private_ip} ansible_user=ubuntu"
}

output "control_public_subnet_id" {
  value = aws_subnet.control_public.id
}

output "managed_public_subnet_id" {
  value = aws_subnet.managed_public.id
}

output "control_internet_gateway_id" {
  value = aws_internet_gateway.control_igw.id
}

output "managed_internet_gateway_id" {
  value = aws_internet_gateway.managed_igw.id
}

output "control_security_group_id" {
  value = aws_security_group.control.id
}

output "managed_security_group_id" {
  value = aws_security_group.managed.id
}

output "ubuntu_ami_id" {
  value = data.aws_ami.ubuntu_jammy.id
}
