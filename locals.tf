locals { ## Used to create either 1 or 0 Internet Gateways
  igw_count = var.IGW ? 1 : 0
}

locals { ## NAT Gateway will be created only if IGW is created
  nat_count = var.IGW ? length(var.public_subnet_cidr_range) : 0
}