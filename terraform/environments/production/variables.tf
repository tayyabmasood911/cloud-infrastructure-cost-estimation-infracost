variable "environment" {
  description = "Target deployment tier"
  type        = string
  default     = "production"
}

variable "region" {
  description = "AWS target region"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "node_instance_type" {
  description = "EC2 instance type for EKS worker nodes"
  type        = string
  default     = "m5.large"
}

variable "node_desired_capacity" {
  description = "Desired number of worker nodes"
  type        = number
  default     = 3
}

variable "db_master_username" {
  description = "Master username for Aurora PostgreSQL (password managed by AWS Secrets Manager)"
  type        = string
  default     = "dbadmin"
}
