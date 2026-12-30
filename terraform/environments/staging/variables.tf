variable "environment" {
  description = "Target deployment tier"
  type        = string
  default     = "staging"
}

variable "region" {
  description = "AWS target region"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.1.0.0/16"
}

variable "db_username" {
  description = "Master username for staging PostgreSQL instance"
  type        = string
  default     = "stagingadmin"
}
