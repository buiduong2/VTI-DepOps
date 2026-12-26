resource "aws_security_group" "jenkins" {
  name        = "${var.owner}-${var.project_name}-jenkins-sg"
  description = "Security group for Jenkins EC2"
  vpc_id      = data.aws_vpc.default.id

  tags = {
    Name    = "${var.owner}-${var.project_name}-jenkins-sg"
    Project = var.project_name
    Owner   = var.owner
  }
}

resource "aws_vpc_security_group_ingress_rule" "management_ssh" {
  security_group_id = aws_security_group.jenkins.id
  description       = "Allow SSH from Management EC2"
  cidr_ipv4         = var.management_ssh_cidr
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "admin_ssh" {
  security_group_id = aws_security_group.jenkins.id
  description       = "Allow SSH from administrator"
  cidr_ipv4         = var.admin_ssh_cidr
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}

resource "aws_vpc_security_group_egress_rule" "outbound" {
  security_group_id = aws_security_group.jenkins.id
  description       = "Allow outbound traffic"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}