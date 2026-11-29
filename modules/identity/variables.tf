variable "project" {
  description = "Nombre del proyecto, usado como prefijo de recursos"
  type        = string
}

variable "environment" {
  description = "Nombre del entorno (dev, prod, ...)"
  type        = string
}

variable "data_bucket_name" {
  description = "Nombre del bucket S3 del Lakehouse al que acceden los servicios de procesamiento"
  type        = string
}

variable "data_prefix" {
  description = "Prefijo dentro del bucket permitido (sin '/' inicial, ej. 'streaming/'). No puede ser vacío para evitar acceso a todo el bucket."
  type        = string

  validation {
    condition     = length(trimspace(var.data_prefix)) > 0 && !startswith(var.data_prefix, "/") && !strcontains(var.data_prefix, "*")
    error_message = "data_prefix no puede ser vacío, empezar con '/' ni contener '*'."
  }
}

variable "processing_service_principals" {
  description = "Servicios AWS autorizados a asumir el rol de procesamiento (Lambda y Managed Flink)"
  type        = list(string)
  default     = ["lambda.amazonaws.com", "kinesisanalytics.amazonaws.com"]
}

variable "audit_trusted_principal_arns" {
  description = "ARNs de IAM (usuarios/roles/cuenta) autorizados a asumir el rol de auditoría"
  type        = list(string)
}

variable "tags" {
  description = "Tags adicionales para todos los recursos"
  type        = map(string)
  default     = {}
}