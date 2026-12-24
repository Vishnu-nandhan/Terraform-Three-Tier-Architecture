output "sg_id" {
  description = "Displays the output of the SG id so other modules could read it"
  value = aws_security_group.SecurityGroup.id
}