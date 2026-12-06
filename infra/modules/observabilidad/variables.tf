variable "name_prefix" {
  description = "Prefijo de los recursos, por ejemplo tero-dev"
  type        = string
}

variable "environment" {
  description = "Ambiente que se monitorea (dev, test o prod)"
  type        = string
}

variable "region" {
  description = "Región de AWS"
  type        = string
}

variable "cluster_name" {
  description = "Nombre del clúster ECS"
  type        = string
}

variable "service_name" {
  description = "Nombre del servicio ECS que se monitorea"
  type        = string
}

variable "alb_arn_suffix" {
  description = "Sufijo del ARN del balanceador, como lo usa CloudWatch en sus métricas"
  type        = string
}

variable "ui_target_group_arn_suffix" {
  description = "Sufijo del ARN del grupo de destino de la tienda"
  type        = string
}

variable "log_group_name" {
  description = "Grupo de logs donde escriben los contenedores"
  type        = string
}

variable "lab_role_arn" {
  description = "Rol que ejecuta la función Lambda"
  type        = string
}

variable "cpu_alarm_threshold" {
  description = "Porcentaje de CPU de la tarea a partir del cual salta la alarma"
  type        = number
  default     = 80
}

variable "log_retention_days" {
  description = "Días que se conservan los logs de la función Lambda"
  type        = number
  default     = 7
}
