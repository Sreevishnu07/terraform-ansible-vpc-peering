resource "aws_vpc" "control"{
    cidr_block = var.control_vpc_cidr
    enable_dns_support = true
    enable_dns_hostnames = true
    tags = merge(local.common_tags,{
        Name = "${local.practical_name}-control-vpc"
        Role = "Control-network"
    })
}

resource "aws_vpc" "managed"{
    cidr_block = var.managed_vpc_cidr
    enable_dns_support = true
    enable_dns_hostnames = true
    tags = merge(local.common_tags,{
        Name = "${local.practical_name}-managed-vpc"
        Role = "Managed-network"
    })
}

resource "aws_internet_gateway" "control_igw"{
    vpc_id = aws_vpc.control.id
    tags = merge(local.common_tags,{
        Name = "${local.practical_name}-control-igw"
        Role = "Control-Internet-Gateway"
    })
}

resource "aws_internet_gateway" "managed_igw"{
    vpc_id = aws_vpc.managed.id
    tags = merge(local.common_tags,{
        Name = "${local.practical_name}-managed-igw"
        Role = "Managed-Internet-Gateway"
    })
}

resource "aws_subnet" "control_public"{
    vpc_id = aws_vpc.control.id
    cidr_block = var.control_public_subnet_cidr
    availability_zone = var.availability_zone
    map_public_ip_on_launch = true
    tags = merge(local.common_tags,{
        Name = "${local.practical_name}-control-public-subnet"
        Tier = "Public"
        Role = "Ansible control network"
    })
}

resource "aws_subnet" "managed_public"{
    vpc_id = aws_vpc.managed.id
    cidr_block = var.managed_public_subnet_cidr
    availability_zone = var.availability_zone
    map_public_ip_on_launch = true
    tags = merge(local.common_tags,{
        Name = "${local.practical_name}-managed-public-subnet"
        Tier = "Public"
        Role = "Ansible managed nodes"
    })
}

resource "aws_route_table" "control_public_rt"{
    vpc_id = aws_vpc.control.id
    tags = merge(local.common_tags,{
        Name = "${local.practical_name}-control-public-rt"
        Tier = "Public"
    })
}

resource "aws_route_table" "managed_public_rt"{
    vpc_id = aws_vpc.managed.id
    tags = merge(local.common_tags,{
        Name = "${local.practical_name}-managed-public-rt"
        Tier = "Public"
    })
}

resource "aws_route" "control_public_internet"{
    route_table_id = aws_route_table.control_public_rt.id
    destination_cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.control_igw.id
}

resource "aws_route" "managed_public_internet"{
    route_table_id = aws_route_table.managed_public_rt.id
    destination_cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.managed_igw.id
}
resource "aws_route_table_association" "control_public" {
  subnet_id      = aws_subnet.control_public.id
  route_table_id = aws_route_table.control_public_rt.id
}

resource "aws_route_table_association" "workload_public" {
  subnet_id      = aws_subnet.managed_public.id
  route_table_id = aws_route_table.managed_public_rt.id
}

resource "aws_vpc_peering_connection" "control_to_managed"{
    vpc_id = aws_vpc.control.id
    peer_vpc_id = aws_vpc.managed.id
    auto_accept = true
    tags = merge(local.common_tags,{
        Name = "${local.practical_name}-control-managed-peering"
        Side = "Requester-and-accepter-same-account"
    })
}

resource "aws_route" "control_public_to_managed"{
    route_table_id = aws_route_table.control_public_rt.id
    destination_cidr_block = var.managed_vpc_cidr
    vpc_peering_connection_id = aws_vpc_peering_connection.control_to_managed.id
}
resource "aws_route" "managed_public_to_control"{
    route_table_id = aws_route_table.managed_public_rt.id
    destination_cidr_block = var.control_vpc_cidr
    vpc_peering_connection_id = aws_vpc_peering_connection.control_to_managed.id
}

