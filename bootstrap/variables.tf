variable "region" {
  description = "Región de AWS donde se crea el backend."
  type        = string
  default     = "us-east-1"
}

variable "project" {
  description = "Nombre del proyecto (se usa como prefijo)."
  type        = string
  default     = "dataplatform"
}

variable "state_bucket_name" {
  description = "Nombre del bucket S3 para el estado. Si es null se genera uno único con la cuenta y región."
  type        = string
  default     = null
}

variable "lock_table_name" {
  description = "Nombre de la tabla DynamoDB para el locking."
  type        = string
  default     = "terraform-state-lock"
}

variable "tags" {
  description = "Tags comunes."
  type        = map(string)
  default     = { ManagedBy = "terraform", Component = "tf-backend" }
}