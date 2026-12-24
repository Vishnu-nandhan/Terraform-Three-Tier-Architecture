resource "aws_instance" "EC2" {
    count = var.ec2-instance.instance_count
    ami = var.ec2-instance.ami
    instance_type = var.ec2-instance.instance_type
    subnet_id = element(var.private-subnet-ids, count.index)
    vpc_security_group_ids = [var.vpc_sg]
    user_data = var.ec2-instance.user_data
    iam_instance_profile = var.iam_instance_profile
}