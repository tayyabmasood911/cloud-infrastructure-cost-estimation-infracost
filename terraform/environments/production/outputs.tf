output "eks_cluster_name" {
  description = "EKS cluster identifier"
  value       = aws_eks_cluster.prod.name
}

output "aurora_endpoint" {
  description = "Aurora serverless cluster endpoint"
  value       = aws_rds_cluster.aurora.endpoint
}

output "alb_dns_name" {
  description = "Public ALB DNS name"
  value       = aws_lb.app.dns_name
}
