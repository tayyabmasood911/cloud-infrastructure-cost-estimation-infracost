output "staging_db_endpoint" {
  description = "Staging database endpoint"
  value       = aws_db_instance.staging.endpoint
}
