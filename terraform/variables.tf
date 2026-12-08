variable "aws_region" {
  description = "AWS region for the networking lab"
  type        = string
  default     = "us-east-1"
}

variable "aws_profile" {
  description = "AWS CLI profile"
  type        = string
  default     = "aws-dev"
}

variable "environment_name" {
  description = "Name used to identify project resources"
  type        = string
  default     = "networking-lab"
}

variable "enable_nat_gateway" {
  description = "Whether to create a NAT Gateway"
  type        = bool
  default     = false
}

variable "instance_type" {
  description = "EC2 instance type for the web server"
  type        = string
  default     = "t3.micro"
}

variable "certificate_arn" {
  description = "ARN of the ACM certificate for the domain"
  type        = string
}

variable "domain_name" {
  description = "Registered domain name"
  type        = string
}

variable "hosted_zone_id" {
  description = "ID of the existing Route 53 public hosted zone"
  type        = string
}
