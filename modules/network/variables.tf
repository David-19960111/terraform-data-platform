variable "project" {
  description = "Nombre del proyecto, usado como prefijo de recursos"
  type        = string
}

variable "environment" {
  description = "Nombre del entorno (dev, prod, ...)"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR de la VPC"
  type        = string

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr debe ser un CIDR IPv4 válido"
  }
}

variable "azs_count" {
  description = "Cantidad de zonas de disponibilidad (una subred privada por AZ). Mínimo 2."
  type        = number
  default     = 2

  validation {
    condition     = var.azs_count >= 2 && var.azs_count <= 6
    error_message = "azs_count debe estar entre 2 y 6"
  }
}

variable "subnet_newbits" {
  description = "Bits adicionales para calcular las subredes (ej. VPC /16 + 4 = subredes /20)"
  type        = number
  default     = 4
}

variable "tags" {
  description = "Tags adicionales para todos los recursos"
  type        = map(string)
  default     = {}
}