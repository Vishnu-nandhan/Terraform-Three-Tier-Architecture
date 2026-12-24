resource "aws_vpc" "ThreeTierVPC" {
    cidr_block = var.VPC_Cidr_range
    enable_dns_support = true
    enable_dns_hostnames = true
    tags = {
      Name = join("_", [var.environment, var.VPC_Name])
    }
}

resource "aws_subnet" "Public_Subnet" {
  vpc_id = aws_vpc.ThreeTierVPC.id
  count = length(var.public_subnet_cidr_range) #Calculates the CIDR Range
  cidr_block = var.public_subnet_cidr_range[count.index]
  availability_zone = element(var.availability_zones, count.index)
  map_public_ip_on_launch = true
  tags = {
    Name = "${var.environment}-public-subnet-${count.index + 1}"
  }

  depends_on = [ aws_vpc.ThreeTierVPC ]
}

resource "aws_subnet" "Private_Subnet" {
  vpc_id = aws_vpc.ThreeTierVPC.id
  count = length(var.private_subnet_cidr_range) #Calculates the CIDR Range
  cidr_block = var.private_subnet_cidr_range[count.index]
  availability_zone = element(var.availability_zones, count.index)
  map_public_ip_on_launch = false
  tags = {
    Name = "${var.environment}-private-subnet-${count.index + 1}"
  }
  depends_on = [ aws_vpc.ThreeTierVPC ]
}

resource "aws_subnet" "Isolated_Subnet" {
  vpc_id = aws_vpc.ThreeTierVPC.id
  count = length(var.isolated_subnet_cidr_range) #Calculates the CIDR Range
  cidr_block = var.isolated_subnet_cidr_range[count.index]
  availability_zone = element(var.availability_zones, count.index)
  map_public_ip_on_launch = false
  tags = {
    Name = "${var.environment}-db-subnet-${count.index + 1}"
  }

  depends_on = [ aws_vpc.ThreeTierVPC ]
}

########## Created IGW, routetable and it's rules ############

resource "aws_internet_gateway" "InternetGW" {
  vpc_id = aws_vpc.ThreeTierVPC.id
  count = local.igw_count
  tags = {
    Name = "${var.environment}-InternetGW-${count.index + 1}"
  }
}

resource "aws_route_table" "InternetGW-RT" {
  vpc_id = aws_vpc.ThreeTierVPC.id
  tags = {
    Name = "${var.environment}-InternetGW-RT01"
  }
}

resource "aws_route" "IGWRouteRules" {
  count = local.igw_count
  route_table_id = aws_route_table.InternetGW-RT.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id = aws_internet_gateway.InternetGW[count.index].id
}

resource "aws_route_table_association" "PublicSubnetAssociate" {
  count = length(var.public_subnet_cidr_range)
  route_table_id = aws_route_table.InternetGW-RT.id
  subnet_id = aws_subnet.Public_Subnet[count.index].id
}

########## Created NAT, routes and associates ############

resource "aws_eip" "EIPAllocation" {
  count = local.nat_count
  domain = "vpc"
}

resource "aws_nat_gateway" "NATGWs" {
  allocation_id = aws_eip.EIPAllocation[count.index].id
  count = local.nat_count
  subnet_id = aws_subnet.Public_Subnet[count.index].id
  tags = {
    Name = "${var.environment}-NatGW-${count.index + 1}"
  }

  depends_on = [aws_internet_gateway.InternetGW]
}

resource "aws_route_table" "NATGW-RT" {
  count = length(aws_nat_gateway.NATGWs)
  vpc_id = aws_vpc.ThreeTierVPC.id
  tags = {
    Name = "${var.environment}-NATGW-RT-${count.index + 1}"
  }
}

resource "aws_route" "NATGWRouteRules" {
  count = length(aws_route_table.NATGW-RT)

  route_table_id = aws_route_table.NATGW-RT[count.index].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id = aws_nat_gateway.NATGWs[count.index].id
}

resource "aws_route_table_association" "PrivateSubnetAssociate" {
  count = length(aws_route_table.NATGW-RT) > 0 ? length(var.private_subnet_cidr_range) : 0
  route_table_id = aws_route_table.NATGW-RT[count.index].id
  subnet_id = aws_subnet.Private_Subnet[count.index].id
}

######### Created db routes and associates ############################

resource "aws_route_table" "IsolatedDB-RT" {
  vpc_id = aws_vpc.ThreeTierVPC.id
  tags = {
    Name = "${var.environment}-IsolatedDB-RT"
  }
}

resource "aws_route_table_association" "IsolatedSubnetAssociate" {
  count          = length(var.isolated_subnet_cidr_range)
  subnet_id      = aws_subnet.Isolated_Subnet[count.index].id
  route_table_id = aws_route_table.IsolatedDB-RT.id
}

############# Created SG and rules using a self-build module called security-group #############

module "alb-sg" {
  source = "./modules/security_group"
  sg_name = "${var.environment}-ALB-SecurityGroup"
  sg-description = "A Security Group created for ALB"
  vpc_id = aws_vpc.ThreeTierVPC.id

  sg_ingress = {
    alb_http ={
      cidr_ipv4 = "0.0.0.0/0"
      from_port = 80
      to_port = 80
      ip_protocol = "tcp"
    }

    alb_https = {
      cidr_ipv4 = "0.0.0.0/0"
      from_port = 443
      to_port = 443
      ip_protocol = "tcp"
    }
  }

  sg_egress = {
    alb_to_app = {
      cidr_ipv4 = "0.0.0.0/0"
      from_port = 80
      to_port = 80
      ip_protocol = "tcp"
    }
  }
}

module "app-sg" {
  source = "./modules/security_group"
  sg_name = "${var.environment}-Application-SecurityGroup"
  sg-description = "The SG Group created for the application deployed in Application layer"
  vpc_id = aws_vpc.ThreeTierVPC.id

  sg_ingress = {
    app_from_alb = {
      referenced_security_group_id = module.alb-sg.sg_id
      from_port = 80
      to_port = 80
      ip_protocol = "tcp"
  }
}

  sg_egress = {
    app_to_db = {
      cidr_ipv4 = "0.0.0.0/0"
      from_port = 3306
      to_port = 3306
      ip_protocol = "tcp"
    }

    http_out = { ## Needed for SSM Session Manager
      cidr_ipv4 = "0.0.0.0/0"
      from_port = 443
      to_port = 443
      ip_protocol = "tcp"
    }

    http_80_out = {
      cidr_ipv4 = "0.0.0.0/0"
      from_port = 80
      to_port = 80
      ip_protocol = "tcp"
    }
  }
}

module "db-sg" {
  source = "./modules/security_group"
  sg_name = "${var.environment}-Database-SecurityGroup"
  sg-description = "The SG Group created for the RDS deployed in Database tier"
  vpc_id = aws_vpc.ThreeTierVPC.id

  sg_ingress = {
    db_ingress = {
      referenced_security_group_id = module.app-sg.sg_id
      from_port = 3306
      to_port = 3306
      ip_protocol = "tcp"
    }
  }
}

########## Created a DB Instance ################

module "DB" {
  source = "./modules/database"
  subnet-group = {
    name = "${var.environment}-db-subnets"
    subnet_ids = aws_subnet.Isolated_Subnet[*].id
  }

  database = {
    identifier = "${var.environment}-threetierdb"
    engine = "mysql"
    instance_class = var.db_instance_class

    skip_final_snapshot = true
    network_type = "IPV4"
    allocated_storage = 20
    engine_version = "9.7.4"
    storage_type = "gp2"

    db_name = "main"
    manage_master_user_password = true
    username = var.db-username

    vpc_security_group_ids = [module.db-sg.sg_id]
  }
}

## Creating the ALB and Target Groups

module "ApplicationLB" {
  source = "./modules/loadbalancer"
  vpc_id = aws_vpc.ThreeTierVPC.id
  lb-details = {
      load_balancer_type = "application"
      name = "${var.environment}-Application-LB"
      internal = false
      ip_address_type = "ipv4"

      security_groups = module.alb-sg[*].sg_id
      subnets = aws_subnet.Public_Subnet[*].id
    }

  alb-listener = {
    http = {
      port = 80
      protocol = "HTTP"

      default_action = {
        type = "redirect"

        redirect = {
          port = 443
          protocol = "HTTPS"
          status_code = "HTTP_301"
        }
      }
    }

    https = {
      port = 443
      protocol = "HTTPS"
      ssl_policy = "ELBSecurityPolicy-TLS13-1-2-2021-06" 
      certificate_arn = aws_acm_certificate_validation.validating.certificate_arn ## Attaching the validating arn so the certificate will be attached only after ISSUED

      default_action = {
        type = "forward"
      }
    }
  }

  target-group = {
      target_type = "instance"
      name = "${var.environment}-ALB-TG"
      port = 80
      ip_address_type = "ipv4"
      vpc_id = aws_vpc.ThreeTierVPC.id

      health_check = {
        protocol = "HTTP"
        port = "traffic-port"
        path = "/"
      }
    }

   tg-attachment = {
    # target_group_key = aws
    target_id = module.app-ec2.ec2_ids
    port = 80
  }
  }

## Creating an IAM for SSM and connecting with DB

resource "aws_iam_role" "ec2_instances" {
  name = "${var.environment}-ssm-and-db-connect"

  assume_role_policy = jsonencode(
    {
      Version = "2012-10-17"
      Statement = [
        {
          Sid = "AllowEC2AssumeRole"
          Effect = "Allow"
          Principal = { Service = "ec2.amazonaws.com"}
          Action = "sts:AssumeRole"
        }
      ]
    }
  )
}

### Attached an aws managed policy to access ec2 via SSM

resource "aws_iam_role_policy_attachment" "SSM_policy" {
  role = aws_iam_role.ec2_instances.id
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

### Inline policy to read the RDS secrets stored in Secrets

resource "aws_iam_role_policy" "RDS-Secret" {
  name = "AllowReadRDSSecret"
  role = aws_iam_role.ec2_instances.id

  policy = jsonencode(
    {
      Version = "2012-10-17"
      Statement = [
        {
          Sid = "AllowReadRDSSecret"
          Effect = "Allow"
          Action = "secretsmanager:GetSecretValue"
          Resource = module.DB.db-secret-arn ## Add the variable here later that holds the secret 
        }
      ]
    }
  )
}  

resource "aws_iam_instance_profile" "EC2InstanceProfile" {
  name = "${var.environment}-ec2-instance-profile"
  role = aws_iam_role.ec2_instances.id
}

## Deploying EC2's

data "aws_region" "current" {}

module "app-ec2" {
  source = "./modules/ec2"
  vpc_sg = module.app-sg.sg_id
  iam_instance_profile = aws_iam_instance_profile.EC2InstanceProfile.name
  private-subnet-ids = aws_subnet.Private_Subnet[*].id
  ec2-instance = {
    instance_count = var.ec2_instance_count
    # instance_count = 4 
    ami = var.ami-id
    instance_type = var.ec2_instance_type
    # instance_type = "t3.micro"
    vpc_security_group_ids = module.app-sg.sg_id
    user_data = templatefile("./user-data/user_data.sh.tftpl", 
    {
        db_endpoint   = module.DB.db-endpoint
        db_secret_arn = module.DB.db-secret-arn
        db_name       = "main"
        aws_region    = data.aws_region.current.region
    }
    )
  }

  depends_on = [ aws_iam_instance_profile.EC2InstanceProfile ]
}

## Setting up the DNS (Since I bought a domain and already pre-set the hosted zone, using the data resource)

data "aws_route53_zone" "Website" {
  name = var.website
  private_zone = false
}

resource "aws_route53_record" "A" {
  zone_id = data.aws_route53_zone.Website.id
  name = var.website
  type = "A"

  alias {
    name = module.ApplicationLB.load-balancer-dns
    zone_id = module.ApplicationLB.load-balancer-zone_id ## The zone id of the created Load Balancer
    evaluate_target_health = true
  }
}

### Provided a certificate for HTTPS connection

resource "aws_acm_certificate" "https_cert" {  ## Certification request
  domain_name = var.website
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "validation_record" { ## Proving that we own the domain
  for_each = {
    for objects in aws_acm_certificate.https_cert.domain_validation_options : objects.domain_name => objects
  }
  zone_id = data.aws_route53_zone.Website.id
  name = each.value.resource_record_name
  type = each.value.resource_record_type
  records = [each.value.resource_record_value]
  ttl = 60
}

resource "aws_acm_certificate_validation" "validating" { ## The wait to get a FQDN (Fully Qualified domain name)
  certificate_arn = aws_acm_certificate.https_cert.arn
  validation_record_fqdns = [for record in aws_route53_record.validation_record: record.fqdn]
}

module "WAF-Setup" {
  source = "./modules/waf"
  waf_name = "${var.environment}-three-tier-waf"
  resource-arn = module.ApplicationLB.load-balancer-arn
}