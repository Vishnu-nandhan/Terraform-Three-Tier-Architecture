resource "aws_db_subnet_group" "DatabaseSubnets" {
  name = var.subnet-group.name
  subnet_ids = var.subnet-group.subnet_ids

  tags = {
    Name = "db-subnets"
  }
}

resource "aws_db_instance" "MainDatabase" {
  identifier = var.database.identifier
  engine = var.database.engine
  instance_class = var.database.instance_class

  skip_final_snapshot = var.database.skip_final_snapshot
  network_type = var.database.network_type
  allocated_storage = var.database.allocated_storage
  engine_version = var.database.engine_version
  storage_type = var.database.storage_type

  db_name = var.database.db_name
  manage_master_user_password = var.database.manage_master_user_password
  username = var.database.username

  db_subnet_group_name = aws_db_subnet_group.DatabaseSubnets.name
  vpc_security_group_ids = var.database.vpc_security_group_ids
}
