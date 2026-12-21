# main.tf: WHAT to build. Not written yet.
# Next step: create ../modules/ for RDS and call it here (same layout as KMS and EKS).
# Find the Data VPC and its 3 private subnets
data "aws_vpc" "data" {
  tags = { Name = "Dev-Data-VPC" }
}

data "aws_subnets" "data_private" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.data.id]
  }
  filter {
    name   = "cidr-block"
    values = ["10.150.11.0/24", "10.150.12.0/24", "10.150.13.0/24"]
  }
}

# Which subnets the database can use
resource "aws_db_subnet_group" "mysql" {
  name       = "dev-mysql-subnets"
  subnet_ids = data.aws_subnets.data_private.ids
}

# Allow MySQL (3306) from the Apps VPC (EKS) and the Ops VPC
resource "aws_security_group" "mysql" {
  name   = "dev-mysql-sg"
  vpc_id = data.aws_vpc.data.id

  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["10.140.0.0/16", "10.160.0.0/16"]
  }
}

# The database
resource "aws_db_instance" "mysql" {
  identifier     = "dev-ledger-mysql"
  engine         = "mysql"
  engine_version = "8.4"
  instance_class = "db.t4g.micro"

  allocated_storage = 20
  storage_encrypted = true

  db_name                     = "ledgerdb"
  username                    = "ledgeradmin"
  manage_master_user_password = true

  db_subnet_group_name   = aws_db_subnet_group.mysql.name
  vpc_security_group_ids = [aws_security_group.mysql.id]
  publicly_accessible    = false

  skip_final_snapshot = true
}

output "endpoint" {
  value = aws_db_instance.mysql.address
}