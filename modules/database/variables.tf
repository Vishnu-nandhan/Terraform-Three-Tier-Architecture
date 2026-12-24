variable "subnet-group" {
  type = object({
    name = optional(string)
    subnet_ids = optional(list(string))
  })
}

variable "database" {
  type = object({
    identifier = string
    engine = string
    instance_class = string

    skip_final_snapshot = optional(bool, true)
    network_type = optional(string, "IPV4")
    allocated_storage = number
    engine_version = string
    storage_type = optional(string, "gp2")

    db_name = string
    manage_master_user_password = optional(bool)
    username = string

    db_subnet_group_name = optional(string)
    vpc_security_group_ids = list(string)
  })
}