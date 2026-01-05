/*

1. RDS TF Resource 
2. Security Group
    - 3306 port
      - attach Security grp with the RDS Resource
      - cidr_blocks = (Allowed IP Addresses Only)
*/

# RDS Security Group
resource "aws_security_group" "sg_rds" {
  name_prefix = "tf-rds-mysql-"
  vpc_id      = data.aws_vpc.default.id
  description = "Security group for MySQL RDS instance"

  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.tf_ec2_sg.id]
    description     = "MySQL access from EC2"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "rds-mysql-sg"
  }
}

# RDS Subnet Group
resource "aws_db_subnet_group" "rds_subnet_group" {
  name       = "rds-mysql-subnet-group"
  subnet_ids = data.aws_subnets.default.ids

  tags = {
    Name = "RDS MySQL Subnet Group"
  }
}

# RDS MySQL Instance
resource "aws_db_instance" "mysql_rds" {
  identifier             = "nodejs-mysql-db"
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  storage_type           = "gp2"
  
  db_name  = "nodejsdb"
  username = "admin"
  password = "YourSecurePassword123!"  # Change this!
  
  vpc_security_group_ids = [aws_security_group.sg_rds.id]
  db_subnet_group_name   = aws_db_subnet_group.rds_subnet_group.name
  
  publicly_accessible = false
  skip_final_snapshot = true
  
  tags = {
    Name = "NodeJS-MySQL-RDS"
  }
}

output "rds_endpoint" {
  value       = aws_db_instance.mysql_rds.endpoint
  description = "RDS MySQL endpoint"
}

output "rds_db_name" {
  value = aws_db_instance.mysql_rds.db_name
}
