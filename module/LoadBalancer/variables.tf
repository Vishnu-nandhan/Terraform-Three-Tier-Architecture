variable "vpc_id" {
  description = "The ID of the VPC where resources will be deployed"
  type        = string

  validation {
    condition     = can(regex("^vpc-", var.vpc_id))
    error_message = "The vpc_id value must be a valid AWS VPC ID starting with 'vpc-'."
  }
}

variable "lb-details" {
  type = object({
    load_balancer_type = string
    name = string
    internal = bool
    ip_address_type = string

    security_groups = list(string)
    subnets = list(string)
  })
}

variable "alb-listener" {
  type = map(object({
    port            = number
    protocol        = string
    ssl_policy      = optional(string)
    certificate_arn = optional(string)

    default_action = object({
      type = string
      
      redirect = optional(object({
        port        = string
        protocol    = string
        status_code = string
      }))
    })
  }))
}

variable "target-group" {
  type = object({
    target_type = optional(string, "instance")
    name = string
    protocol = optional(string, "HTTP")
    port = number
    ip_address_type = optional(string, "ipv4")
    vpc_id = string


    health_check = optional(object({
        protocol = optional(string, "HTTP")
        port = optional(string,  "traffic-port")
        path = optional(string, "/")
    }), {})
  })

  validation {
    condition = can(regex("^[a-zA-Z0-9-]{1,30}$", var.target-group.name))
    error_message = "Target Group Name must contain only alphanumeric characters and hypens"
  }
}

variable "tg-attachment" {
  # type = map(object({
  #   target_group_key = string
  #   target_id = list(string)
  #   port = optional(number, 80)
  # }))

  type = object({
    target_group_key = optional(string)
    target_id = list(string)
    port = optional(number, 80)
  })

  # default = {}
}

