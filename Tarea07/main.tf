provider "aws" {
  region = "us-east-1"
}

// crear el SG de EC2"
resource "aws_security_group" "mi-sg-ec2" {
  name        = "mi-security-group-terraform-ec2"
  description = "Security Group para mi instancia de terraform"
  vpc_id      = "vpc-0122b2d4ff694cb1f"
}

// crear el SG de ELB"
resource "aws_security_group" "mi-sg-elb" {
  name        = "mi-security-group-terraform-elb"
  description = "Security Group para mi instancia de terraform"
  vpc_id      = "vpc-0122b2d4ff694cb1f"
}

// Reglas de entrada para las instancia
resource "aws_vpc_security_group_ingress_rule" "regla_ssh_instancias" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "regla_instancia" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  // referencia de destino
  referenced_security_group_id = aws_security_group.mi-sg-elb.id
}

// Reglas de salida para las instancia
resource "aws_vpc_security_group_egress_rule" "all_traffic_instancia" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

// Reglas de entrada para el ELB
resource "aws_vpc_security_group_ingress_rule" "regla_elb" {
  security_group_id = aws_security_group.mi-sg-elb.id
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

// Reglas de salida para el ELB
resource "aws_vpc_security_group_egress_rule" "all_traffic_elb" {
  security_group_id = aws_security_group.mi-sg-elb.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

//Creacion de las instancias
resource "aws_instance" "mi_instancia_web" {
  ami             = "ami-03131b864b200af53"                                 
  instance_type   = "t2.medium"                            
  key_name        = "mi-primera-llaves-ja"                             
  count           = 3      
  tags = {
    Name = "Mi instancia ELB - ${count.index + 1}" 
  }

  vpc_security_group_ids = [aws_security_group.mi-sg-ec2.id]
}