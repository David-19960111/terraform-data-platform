variable "environment" {
  description = "Nombre del entorno."
  type        = string
  default     = "dev"
}

variable "region" {
  description = "Región de AWS."
  type        = string
  default     = "us-east-1"
}

variable "project" {
  description = "Nombre del proyecto."
  type        = string
  default     = "dataplatform"
}

variable "vpc_cidr" {
  description = "CIDR de la VPC de datos."
  type        = string
  default     = "10.10.0.0/16"
}

variable "data_bucket_name" {
  description = "Bucket S3 del Lakehouse sobre el que operan los servicios de procesamiento."
  type        = string
}

variable "data_prefix" {
  description = "Prefijo del bucket permitido para los servicios de procesamiento."
  type        = string
  default     = "streaming/"
}
