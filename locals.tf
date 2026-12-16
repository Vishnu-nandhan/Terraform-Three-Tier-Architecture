locals {
  igw_count = var.IGW ? 1 : 0
}

locals {
  nat_count = var.IGW ? length(var.public_subnet_cidr_range) : 0
}