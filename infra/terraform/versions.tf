terraform {
  required_version = ">= 1.5.0"

  backend "s3" {
    bucket  = "hospital-management-tfstate-262995338754"
    key     = "eks-app/terraform.tfstate"
    region  = "ap-southeast-2"
    encrypt = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}

