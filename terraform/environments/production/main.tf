provider "aws" {
  region = var.region
  default_tags {
    tags = {
      Environment = var.environment
      ManagedBy   = "Terraform"
      FinOpsTag   = "CostTracking"
      Owner       = "Tayyab Masood"
    }
  }
}

# 1. Production VPC & Multi-AZ NAT Gateway
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags                 = { Name = "vpc-${var.environment}" }
}

resource "aws_subnet" "public" {
  count             = 2
  vpc_id            = aws_vpc.main.id
  cidr_block        = cidrsubnet(var.vpc_cidr, 8, count.index)
  availability_zone = count.index == 0 ? "us-east-1a" : "us-east-1b"
  tags              = { Name = "subnet-public-${count.index + 1}" }
}

resource "aws_subnet" "private" {
  count             = 2
  vpc_id            = aws_vpc.main.id
  cidr_block        = cidrsubnet(var.vpc_cidr, 8, count.index + 10)
  availability_zone = count.index == 0 ? "us-east-1a" : "us-east-1b"
  tags              = { Name = "subnet-private-${count.index + 1}" }
}

resource "aws_eip" "nat" {
  domain = "vpc"
}

# NAT Gateway is a major cloud cost driver ($32.40/mo + $0.045/GB)
resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public[0].id
  tags          = { Name = "nat-gw-${var.environment}" }
}

# 2. Application Load Balancer ($16.20/mo + LCU)
resource "aws_lb" "app" {
  name               = "alb-${var.environment}"
  internal           = false
  load_balancer_type = "application"
  subnets            = aws_subnet.public[*].id
  tags               = { Tier = "PublicIngress" }
}

# 3. AWS EKS Cluster Control Plane ($73.00/mo)
resource "aws_iam_role" "eks_cluster" {
  name = "role-eks-cluster-${var.environment}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{ Action = "sts:AssumeRole", Effect = "Allow", Principal = { Service = "eks.amazonaws.com" } }]
  })
}

resource "aws_eks_cluster" "prod" {
  name     = "eks-${var.environment}"
  role_arn = aws_iam_role.eks_cluster.arn

  vpc_config {
    subnet_ids = aws_subnet.private[*].id
  }
}

# 4. EKS Node Group: 3x m5.large (~$70.08/mo per instance) + 100GB gp3 EBS
resource "aws_iam_role" "eks_nodes" {
  name = "role-eks-nodes-${var.environment}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{ Action = "sts:AssumeRole", Effect = "Allow", Principal = { Service = "ec2.amazonaws.com" } }]
  })
}

resource "aws_eks_node_group" "workers" {
  cluster_name    = aws_eks_cluster.prod.name
  node_group_name = "ng-workers-${var.environment}"
  node_role_arn   = aws_iam_role.eks_nodes.arn
  subnet_ids      = aws_subnet.private[*].id
  instance_types  = [var.node_instance_type]
  disk_size       = 100

  scaling_config {
    desired_size = var.node_desired_capacity
    max_size     = 10
    min_size     = 2
  }
}

# 5. Aurora PostgreSQL Serverless v2 Cluster
resource "aws_rds_cluster" "aurora" {
  cluster_identifier = "aurora-${var.environment}"
  engine             = "aurora-postgresql"
  engine_mode        = "provisioned"
  engine_version     = "15.4"
  database_name      = "production"
  master_username    = "dbadmin"
  master_password    = "SuperSecureP@ssw0rd123!"
  skip_final_snapshot = true

  serverlessv2_scaling_configuration {
    max_capacity = 16.0
    min_capacity = 0.5
  }
}

# 6. S3 Data Lake Bucket
resource "aws_s3_bucket" "data_lake" {
  bucket = "datalake-${var.environment}-analytics-911"
}
