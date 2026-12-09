resource "aws_key_pair" "lab"{
    key_name = var.key_name
    public_key = file(var.public_key_path)
    tags = merge(local.common_tags,{
        Name = "${local.practical_name}-key"
        Role = "SSH-Key"
    })
}