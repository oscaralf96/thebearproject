resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags                 = { Name = "${var.env_name}-vpc" }
}

resource "aws_subnet" "private" {
  count             = 2
  vpc_id            = aws_vpc.main.id
  cidr_block        = cidrsubnet(aws_vpc.main.cidr_block, 8, count.index)
  availability_zone = data.aws_availability_zones.available.names[count.index]
  tags              = { Name = "${var.env_name}-private-${count.index}" }
}

resource "aws_security_group" "lambda_sg" {
  name   = "${var.env_name}-lambda-sg"
  vpc_id = aws_vpc.main.id
  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_vpc_endpoint" "ses" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.us-east-1.email"
  vpc_endpoint_type = "Interface"
  subnet_ids         = aws_subnet.private[*].id
  security_group_ids = [aws_security_group.lambda_sg.id]
  private_dns_enabled = true
}

# Asegúrate de que el SG de la Lambda permita la ENTRADA por el 443 para el Endpoint
resource "aws_security_group_rule" "allow_lambda_to_endpoint" {
  type                     = "ingress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  security_group_id        = aws_security_group.lambda_sg.id # El SG del Endpoint
  source_security_group_id = aws_security_group.lambda_sg.id # El SG de la Lambda (mismo en este caso)
}

data "aws_availability_zones" "available" {}

output "vpc_id" { value = aws_vpc.main.id }
output "private_subnets" { value = aws_subnet.private[*].id }
output "lambda_sg_id" { value = aws_security_group.lambda_sg.id }