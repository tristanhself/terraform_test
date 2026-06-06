// Declare Terraform Version and Providers
terraform {

  // Declare Terraform Version
  required_version = ">=1.8.2"

  // Declare Terraform Providers
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "> 3.0"
    }
  }
}

// Configure AWS Provider
provider "aws" {
  region = var.aws_region
}