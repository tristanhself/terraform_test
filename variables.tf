variable "aws_region" {
  type = string
  description = "AWS Region for Deployment"
}

variable "environment" {
  description = "Environment"
}

variable "service" {
  description = "Service Name"
}

variable "vpc_cidr_block" {
  description = "VPC CIDR Block Range"
}
