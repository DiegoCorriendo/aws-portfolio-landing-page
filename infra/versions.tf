terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Remote state in S3. No DynamoDB lock table needed for single-dev stacks.
  # The bucket is created by the bootstrap stack in /infra-bootstrap (one time).
  # After bootstrap: edit `bucket` below, then `terraform init`.
  backend "s3" {
    bucket  = "acme-dev-s3-terraform-state"
    key     = "landing-page/terraform.tfstate"
    region  = "eu-central-1"
    encrypt = true
  }
}

# Primary provider — used for S3, CloudFront, Route 53, IAM. Set the region in
# variables (defaults to us-east-1 because CloudFront needs the cert there).
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = "prod"
      ManagedBy   = "terraform"
      Repo        = var.github_repo
    }
  }
}