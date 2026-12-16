variable "VPC_Name" {
  description = "The name of the VPC"
  default = "custom-vpc-setup"
}

variable "VPC_Cidr_range" {
  description = "The range of the VPC"
}

variable "public_subnet_cidr_range" {
  description = "The range of the subnet(s) that should be created"
  default = []
}

variable "private_subnet_cidr_range" {
  description = "The range of the subnet(s) that should be created"
  default = []
}

variable "isolated_subnet_cidr_range" {
  description = "The range of the subnet(s) that should be created for database"
  default = []
}

variable "availability_zones" {
  description = "The availability zones in which the subnets needs to be created"
  default = []
}

variable "IGW" {
  type = bool
  default = true
  description = "Select true if you would like to create a Internet Gateway: default - true"
}

variable "db-username" {
  type = string
}

variable "ami-id" {
  description = "AMI Id for Ubuntu"
  default = "ami-02254f23edf01d2b6"
}

variable "website" {
  description = "The name of the website"
}