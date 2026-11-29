terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0, < 7.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

module "artifact_bucket" {
  source = "../"

  bucket_name = var.bucket_name

  tags = {
    Environment = "example"
    ManagedBy   = "Terraform"
    Purpose     = "application-artifacts"
  }
}
