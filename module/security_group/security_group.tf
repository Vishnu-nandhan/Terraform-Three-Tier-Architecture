resource "aws_security_group" "SecurityGroup" {
  name = var.sg_name
  description = var.sg-description
  vpc_id = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "SG-Ingress" {
  for_each = var.sg_ingress

  security_group_id = aws_security_group.SecurityGroup.id
  referenced_security_group_id = each.value.referenced_security_group_id
  cidr_ipv4 = each.value.cidr_ipv4
  from_port = each.value.from_port
  to_port = each.value.to_port
  ip_protocol = each.value.ip_protocol
}

resource "aws_vpc_security_group_egress_rule" "SG-Egress" {
    for_each = var.sg_egress

  security_group_id = aws_security_group.SecurityGroup.id
  referenced_security_group_id = each.value.referenced_security_group_id
  cidr_ipv4 = each.value.cidr_ipv4
  from_port = each.value.from_port
  to_port = each.value.to_port
  ip_protocol = each.value.ip_protocol

}