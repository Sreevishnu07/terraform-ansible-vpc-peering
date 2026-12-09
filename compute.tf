resource "aws_instance" "control"{
    ami = data.aws_ami.ubuntu_jammy.id
    instance_type = var.instance_type
    subnet_id = aws_subnet.control_public.id
    vpc_security_group_ids = [aws_security_group.control.id]
    key_name = aws_key_pair.lab.key_name
    associate_public_ip_address = true
    private_ip = var.control_private_ip

    credit_specification {
        cpu_credits = "standard"
    }
    metadata_options {
        http_endpoint = "enabled" 
        http_tokens = "required"
    }
    root_block_device {
        volume_type = "gp3"
        volume_size = var.volume_size
        encrypted = true
        delete_on_termination = true
    }
    tags = merge(local.common_tags,{
        Name = "${local.practical_name}-Ansible-Control"
        Role = "Ansible-Control-Node"
    })
}
resource "aws_instance" "managed"{
    ami = data.aws_ami.ubuntu_jammy.id
    instance_type = var.instance_type
    subnet_id = aws_subnet.managed_public.id
    vpc_security_group_ids = [aws_security_group.managed.id]
    key_name = aws_key_pair.lab.key_name
    associate_public_ip_address = true
    private_ip = var.managed_private_ip

    credit_specification {
        cpu_credits = "standard"
    }
    metadata_options {
        http_endpoint = "enabled" 
        http_tokens = "required"
    }
    root_block_device {
        volume_type = "gp3"
        volume_size = var.volume_size
        encrypted = true
        delete_on_termination = true
    }
    tags = merge(local.common_tags,{
        Name = "${local.practical_name}-Ansible-Managed"
        Role = "Ansible-Managed-Node"
    })
}
