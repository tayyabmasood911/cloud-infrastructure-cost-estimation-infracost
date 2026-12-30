provider "aws" {
  region = var.region
  default_tags {
    tags = {
      Environment = var.environment
      ManagedBy   = "Terraform"
      FinOpsTier  = "NonProduction"
    }
  }
}

resource "aws_vpc" "staging" {
  cidr_block = var.vpc_cidr
  tags       = { Name = "vpc-${var.environment}" }
}

resource "aws_subnet" "staging_subnet" {
  vpc_id     = aws_vpc.staging.id
  cidr_block = "10.1.1.0/24"
  tags       = { Name = "snet-${var.environment}-1" }
}

# Scaled down single RDS instance for staging (password managed by AWS Secrets Manager)
resource "aws_db_instance" "staging" {
  allocated_storage           = 20
  engine                      = "postgres"
  engine_version              = "15.4"
  instance_class              = "db.t4g.micro"
  username                    = var.db_username
  manage_master_user_password = true
  storage_encrypted           = true
  skip_final_snapshot         = true
}
