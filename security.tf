resource "aws_security_group" "control"{
    name = "control-sg"
    description = "Control node security group"
    vpc_id = aws_vpc.control.id
    tags = merge(local.common_tags,{
        Name = "${local.practical_name}-control-sg"
        Role = "Ansible control node's sg config"
    })
}

resource "aws_security_group" "managed"{
    name = "managed-sg"
    description = "Managed node security group"
    vpc_id = aws_vpc.managed.id
    tags = merge(local.common_tags,{
        Name = "${local.practical_name}-managed-sg"
        Role = "Ansible managed node's sg config"
    })
}

resource "aws_vpc_security_group_ingress_rule" "control_ssh"{
    security_group_id = aws_security_group.control.id
    description = "SSH from admin Vishnus address only"
    cidr_ipv4 = var.admin_cidr
    from_port = 22
    to_port = 22
    ip_protocol = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "control_outbound"{
    security_group_id = aws_security_group.control.id
    description = "outbound access for control node"
    cidr_ipv4 = "0.0.0.0/0"
    ip_protocol = "-1"
}

resource "aws_vpc_security_group_ingress_rule" "managed_ssh_from_control"{
    security_group_id = aws_security_group.managed.id
    description = "SSH from Ansible control node over VPC peering"
    referenced_security_group_id = aws_security_group.control.id
    from_port = 22
    to_port = 22
    ip_protocol = "tcp"
    depends_on = [aws_vpc_peering_connection.control_to_managed]
}

resource "aws_vpc_security_group_ingress_rule" "managed_http_from_admin"{
    security_group_id = aws_security_group.managed.id
    description = "HTTP health checks from admin"
    cidr_ipv4 = var.admin_cidr
    from_port = 80
    to_port = 80
    ip_protocol = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "managed_icmp_from_control"{
    security_group_id = aws_security_group.managed.id
    description = "ICMP connectivity tests from control node"
    referenced_security_group_id = aws_security_group.control.id
    from_port = -1
    to_port = -1
    ip_protocol = "icmp"
    depends_on = [aws_vpc_peering_connection.control_to_managed]
}

resource "aws_vpc_security_group_egress_rule" "managed_outbound_access"{
    security_group_id = aws_security_group.managed.id
    description = "outbound access for managed node"
    cidr_ipv4 = "0.0.0.0/0"
    ip_protocol = "-1"
}



