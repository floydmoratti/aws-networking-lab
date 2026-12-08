
data "aws_ssm_parameter" "ubuntu_2204" {
  name = "/aws/service/canonical/ubuntu/server/22.04/stable/current/amd64/hvm/ebs-gp2/ami-id"
}

# EC2 Instance
resource "aws_instance" "web_server" {
  ami           = data.aws_ssm_parameter.ubuntu_2204.value
  instance_type = var.instance_type

  subnet_id = aws_subnet.private_a.id
  vpc_security_group_ids = [
    aws_security_group.web_server.id
  ]
  iam_instance_profile        = aws_iam_instance_profile.ec2.name
  user_data_replace_on_change = true

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_size           = 8
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  user_data = <<-USERDATA
    #!/bin/bash
    set -e

    apt-get update -y
    apt-get install -y apache2
    systemctl enable apache2
    systemctl start apache2

    cat <<'HTML' > /var/www/html/index.html
    <!DOCTYPE html>
    <html>
    <head>
      <title>AWS Networking Lab</title>
    </head>
    <body>
      <h1>AWS Networking Lab</h1>
      <p>Apache is running successfully!</p>
      <p>EC2 instance: ${var.environment_name}</p>
    </body>
    </html>
    HTML
  USERDATA

  depends_on = [
    aws_iam_role_policy_attachment.ssm
  ]

  tags = merge(local.common_tags, {
    Name = "${var.environment_name}-web-server"
  })
}

# Application Load Balancer
resource "aws_lb" "web" {
  name               = "${var.environment_name}-alb"
  load_balancer_type = "application"
  internal           = false
  ip_address_type    = "ipv4"

  subnets = [
    aws_subnet.public_a.id,
    aws_subnet.public_b.id
  ]

  security_groups = [
    aws_security_group.alb.id
  ]

  tags = merge(local.common_tags, {
    Name = "${var.environment_name}-alb"
  })
}

resource "aws_lb_target_group" "web" {
  name        = "${var.environment_name}-web-tg"
  vpc_id      = aws_vpc.lab_vpc.id
  protocol    = "HTTP"
  port        = 80
  target_type = "instance"

  health_check {
    enabled  = true
    protocol = "HTTP"
    path     = "/"
    matcher  = "200"
  }

  tags = merge(local.common_tags, {
    Name = "${var.environment_name}-web-tg"
  })
}

resource "aws_lb_target_group_attachment" "web" {
  target_group_arn = aws_lb_target_group.web.arn
  target_id        = aws_instance.web_server.id
  port             = 80
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.web.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.web.arn
  port              = 443
  protocol          = "HTTPS"
  certificate_arn   = var.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web.arn
  }
}
