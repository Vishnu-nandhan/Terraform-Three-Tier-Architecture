variable "ec2-instance" {
  type = object({
    instance_count = number
    ami = string
    instance_type = optional(string, "t3.micro")
    # subnet_id = string
    # vpc_security_group_ids = list(string)
    user_data = optional(string, null)
    # iam_instance_profile = optional(string)
  })
}

variable "private-subnet-ids" {
  description = "The Ids of the subnets that the EC2 needs to be deployed"
}

variable "vpc_sg" {
  description = "The Secuity Groups Ids that needs to be linked"
}

variable "iam_instance_profile" {
  description = "The IAM Profile"
}