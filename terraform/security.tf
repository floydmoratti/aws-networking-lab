
# Security Groups
resource "aws_security_group" "alb" {
  name        = "${var.environment_name}-alb-sg"
  description = "Security Group for the ALB"
  vpc_id      = aws_vpc.lab_vpc.id

  tags = merge(local.common_tags, {
    Name = "${var.environment_name}-alb-sg"
  })
}

resource "aws_security_group" "web_server" {
  name        = "${var.environment_name}-web-sg"
  description = "Security Group for the Web Server EC2 Instance"
  vpc_id      = aws_vpc.lab_vpc.id

  tags = merge(local.common_tags, {
    Name = "${var.environment_name}-web-sg"
  })
}

# Ingress Rules
resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id
  description       = "Allow HTTP from the internet"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "alb_https" {
  security_group_id = aws_security_group.alb.id
  description       = "Allow HTTPS from the internet"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "web_server_http_from_alb" {
  security_group_id            = aws_security_group.web_server.id
  description                  = "Allow HTTP from the ALB"
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "alb_all_outbound" {
  security_group_id = aws_security_group.alb.id
  description       = "Allow all outbound traffic"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_vpc_security_group_egress_rule" "web_server_all_outbound" {
  security_group_id = aws_security_group.web_server.id
  description       = "Allow all outbound traffic"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# IAM Roles
resource "aws_iam_role" "ec2" {
  name        = "${var.environment_name}-ec2-role"
  description = "IAM Role for web server EC2 Instance"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = merge(local.common_tags, {
    Name = "${var.environment_name}-ec2-role"
  })
}

resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ec2" {
  name = "${var.environment_name}-ec2-profile"
  role = aws_iam_role.ec2.name
}
