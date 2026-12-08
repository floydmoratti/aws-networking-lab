
# Network Outputs
output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.lab_vpc.id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value = [
    aws_subnet.public_a.id,
    aws_subnet.public_b.id
  ]
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value = [
    aws_subnet.private_a.id,
    aws_subnet.private_b.id
  ]
}

output "nat_gateway_id" {
  description = "ID of the NAT Gateway, if enabled"
  value       = var.enable_nat_gateway ? aws_nat_gateway.nat[0].id : null
}

output "nat_gateway_public_ip" {
  description = "Public IP of the NAT Gateway, if enabled"
  value       = var.enable_nat_gateway ? aws_eip.nat[0].public_ip : null
}


# Security Outputs
output "alb_security_group_id" {
  description = "ID of the ALB security group"
  value       = aws_security_group.alb.id
}

output "web_server_security_group_id" {
  description = "ID of the web server security group"
  value       = aws_security_group.web_server.id
}

output "ec2_instance_profile_name" {
  description = "Name of the EC2 instance profile"
  value       = aws_iam_instance_profile.ec2.name
}


# Compute Outputs
output "web_server_instance_id" {
  description = "ID of the web server EC2 instance"
  value       = aws_instance.web_server.id
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = aws_lb.web.dns_name
}

output "alb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = aws_lb.web.arn
}

output "target_group_arn" {
  description = "ARN of the web server target group"
  value       = aws_lb_target_group.web.arn
}


# DNS Outputs
output "root_domain" {
  description = "Root domain pointing to the ALB"
  value       = aws_route53_record.root.fqdn
}

output "www_domain" {
  description = "WWW subdomain pointing to the ALB"
  value       = aws_route53_record.www.fqdn
}
