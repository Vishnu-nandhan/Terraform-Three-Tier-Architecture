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

variable "domain" {
  description = "The name of the domain in hosted zone"
}

variable "website" {
  description = "The name of the actual domain"
}

variable "environment" {
  type        = string
  description = "Deployment environment (dev, pre-prod, or prod)"

  validation {
    condition     = contains(["dev", "pre-prod", "prod"], var.environment)
    error_message = "Environment must be one of: dev, pre-prod, prod."
  }
}

variable "db_instance_class" {
  type        = string
  description = "RDS instance class for the environment"
}

variable "skip_final_snapshot" {
  type        = bool
  description = "Whether to skip the final DB snapshot when destroying"
}

variable "ec2_instance_count" {
  type        = number
  description = "Number of application EC2 instances to launch"
}

variable "ec2_instance_type" {
  type        = string
  description = "EC2 instance type for the application tier"
}