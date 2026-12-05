variable "environment" {
  description = "Ambiente que se despliega (dev, test o prod)"
  type        = string

  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "El ambiente debe ser dev, test o prod."
  }
}

variable "aws_region" {
  description = "Región de AWS donde se despliega"
  type        = string
  default     = "us-east-1"
}

variable "services" {
  description = "Servicios de Tero que tienen su propio repositorio de imágenes"
  type        = list(string)
  default     = ["catalog", "orders", "ui", "admin", "checkout", "cart", "db"]
}
