variable "project" {
  description = "Nombre del proyecto. Forma parte del nombre de los recursos."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]{1,39}$", var.project))
    error_message = "project admite de 1 a 39 caracteres: minúsculas, números y guiones."
  }
}

variable "environment" {
  description = "Entorno de despliegue (por ejemplo, dev, qa o prod)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]{1,10}$", var.environment))
    error_message = "environment admite de 1 a 10 caracteres: minúsculas, números y guiones."
  }
}

variable "tags" {
  description = "Etiquetas adicionales. Environment y Project se agregan automáticamente."
  type        = map(string)
  default     = {}

  validation {
    condition     = alltrue([for k in keys(var.tags) : !startswith(lower(k), "aws:")])
    error_message = "Las claves de tags no pueden empezar con \"aws:\"."
  }
}

variable "shard_count" {
  description = "Cantidad de shards del stream de Kinesis (modo PROVISIONED)."
  type        = number

  validation {
    condition     = var.shard_count >= 1 && floor(var.shard_count) == var.shard_count
    error_message = "shard_count debe ser un entero mayor o igual a 1."
  }
}

variable "data_lake_bucket_arn" {
  description = "ARN del bucket S3 existente donde Firehose entrega los datos."
  type        = string

  validation {
    condition     = can(regex("^arn:aws[a-z-]*:s3:::[a-z0-9.-]{3,63}$", var.data_lake_bucket_arn))
    error_message = "data_lake_bucket_arn debe ser el ARN de un bucket, sin barra ni prefijo."
  }
}

variable "producer_role_name" {
  description = "Nombre (no ARN) del rol IAM del productor. Si es null, la política se crea sin asociar."
  type        = string
  default     = null

  validation {
    condition     = var.producer_role_name == null || can(regex("^[A-Za-z0-9_+=,.@-]{1,64}$", var.producer_role_name))
    error_message = "producer_role_name debe ser null o un nombre de rol IAM válido."
  }
}
variable "vpc_cidr" {
  description = "CIDR de la VPC de datos."
  type        = string
  default     = "10.10.0.0/16"
}

variable "data_prefix" {
  description = "Prefijo del bucket permitido para los servicios de procesamiento."
  type        = string
  default     = "streaming/"
}

variable "region" {
  description = "Región de AWS."
  type        = string
  default     = "us-east-1"
}

variable "data_bucket_name" {
  description = "Bucket S3 del Lakehouse sobre el que operan los servicios de procesamiento."
  type        = string
}