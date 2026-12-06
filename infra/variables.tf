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

variable "image_tag" {
  description = "Etiqueta de las imágenes a desplegar (commit corto); la pasa el pipeline"
  type        = string
}

variable "task_cpu" {
  description = "CPU de la tarea en unidades de ECS (1024 = 1 vCPU)"
  type        = number
  default     = 1024
}

variable "task_memory" {
  description = "Memoria de la tarea en MB"
  type        = number
  default     = 2048
}

variable "desired_count" {
  description = "Cantidad de tareas encendidas (0 apaga el ambiente sin destruirlo)"
  type        = number
  default     = 1
}

variable "log_retention_days" {
  description = "Días que se conservan los logs en CloudWatch"
  type        = number
  default     = 7
}

variable "cpu_alarm_threshold" {
  description = "Porcentaje de CPU de la tarea a partir del cual salta la alarma"
  type        = number
  default     = 80
}
