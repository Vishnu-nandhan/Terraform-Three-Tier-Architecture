#### Development

environment = "dev"
VPC_Name = "three-tier-vpc"
VPC_Cidr_range = "10.0.0.0/24"
public_subnet_cidr_range = ["10.0.0.0/27", "10.0.0.32/27"]
private_subnet_cidr_range = ["10.0.0.64/27", "10.0.0.96/27"]
isolated_subnet_cidr_range = ["10.0.0.128/27", "10.0.0.160/27"]
availability_zones = ["ap-south-1a", "ap-south-1b"]
db-username = "Vishnuadmin"
domain = "hellnooo.xyz"
website = "dev.hellnooo.xyz"
db_instance_class = "db.t3.micro"
skip_final_snapshot = true
ec2_instance_count = 1
ec2_instance_type =  "t3.micro"