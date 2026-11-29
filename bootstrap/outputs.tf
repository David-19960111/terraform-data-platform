output "state_bucket_name" {
  description = "Bucket S3 del backend (usar en backend.hcl)"
  value       = aws_s3_bucket.state.id
}

output "lock_table_name" {
  description = "Tabla DynamoDB de locking (usar en backend.hcl)"
  value       = aws_dynamodb_table.lock.name
}