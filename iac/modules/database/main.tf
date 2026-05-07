resource "aws_db_subnet_group" "main" {
  name       = "${var.env_name}-db-subnets"
  subnet_ids = var.private_subnets
}

resource "aws_security_group" "rds_sg" {
  name   = "${var.env_name}-rds-sg"
  vpc_id = var.vpc_id
  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [var.lambda_sg_id] # Only Lambda can talk to RDS
  }
}



resource "aws_db_instance" "postgres" {
  identifier           = "${var.env_name}-bearlab-db"
  allocated_storage    = 20
  engine               = "postgres"
  instance_class       = "db.t3.micro"
  db_name              = var.db_name
  username             = var.db_user
  password             = var.db_password
  db_subnet_group_name = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  skip_final_snapshot  = true
}

output "db_endpoint" { value = aws_db_instance.postgres.endpoint }