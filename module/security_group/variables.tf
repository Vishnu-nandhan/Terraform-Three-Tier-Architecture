variable "sg_name" {
    type = string
    default = ""
  description = "Name of the security group created"
}

variable "sg-description" {
  type = string
  description = "The description of the SG created"
  default = ""
}

variable "vpc_id" {
  type = string
  default = ""
  description = "The ID of the VPC where the SG's will be created"
}

variable "sg_ingress" {
  type = map(object({
    cidr_ipv4 = optional(string)
    referenced_security_group_id = optional(string)
    from_port = optional(number)
    to_port = optional(number)
    ip_protocol = optional(string, "tcp")
  }))

  default = {}
}

variable "sg_egress" {
  type = map(object({
    cidr_ipv4 = optional(string)
    referenced_security_group_id = optional(string)
    from_port = optional(number)
    to_port = optional(number)
    ip_protocol = optional(string, "tcp")
  }))

  default = {}
}