output "data_processing_role_arn" {
  description = "ARN del rol de ejecucion para procesamiento de datos (Lambda/Flink)"
  value       = aws_iam_role.processing.arn
}

output "data_processing_role_name" {
  description = "Nombre del rol de procesamiento (para adjuntar politicas futuras, ej. Kinesis)"
  value       = aws_iam_role.processing.name
}

output "audit_role_arn" {
  description = "ARN del rol de solo lectura para auditoria"
  value       = aws_iam_role.audit.arn
}

output "data_lake_bucket_arn" {
  value = "arn:aws:s3:::${var.data_bucket_name}"
}