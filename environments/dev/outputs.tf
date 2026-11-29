output "vpc_id" {
  description = "ID de la VPC."
  value       = module.network.vpc_id
}

output "private_subnet_ids" {
  description = "IDs de subredes privadas."
  value       = module.network.private_subnet_ids
}

output "s3_gateway_endpoint_id" {
  description = "ID del S3 Gateway Endpoint."
  value       = module.network.s3_gateway_endpoint_id
}

output "data_processing_role_arn" {
  description = "ARN del rol de procesamiento (Lambda/Flink)."
  value       = module.identity.data_processing_role_arn
}

output "audit_role_arn" {
  description = "ARN del rol de auditoría de solo lectura."
  value       = module.identity.audit_role_arn
}
