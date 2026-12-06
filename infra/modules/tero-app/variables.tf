variable "name_prefix" {
  description = "Prefijo de los recursos, por ejemplo tero-dev"
  type        = string
}

variable "environment" {
  description = "Ambiente que se despliega (dev, test o prod)"
  type        = string
}

variable "region" {
  description = "Región de AWS"
  type        = string
}

variable "cluster_arn" {
  description = "ARN del clúster ECS donde corre el servicio"
  type        = string
}

variable "vpc_id" {
  description = "VPC donde corren el balanceador y la tarea"
  type        = string
}

variable "subnet_ids" {
  description = "Subredes del balanceador y de la tarea"
  type        = list(string)
}

variable "app_security_group_id" {
  description = "Grupo de seguridad de la tarea"
  type        = string
}

variable "alb_security_group_id" {
  description = "Grupo de seguridad del balanceador"
  type        = string
}

variable "execution_role_arn" {
  description = "Rol que usa ECS para descargar imágenes y leer secretos, y que asume la tarea"
  type        = string
}

variable "registry" {
  description = "Dirección del registro ECR, sin repositorio"
  type        = string
}

variable "image_tag" {
  description = "Etiqueta de las imágenes a desplegar (commit corto)"
  type        = string
}

variable "task_cpu" {
  description = "CPU de la tarea en unidades de ECS (1024 = 1 vCPU)"
  type        = number
}

variable "task_memory" {
  description = "Memoria de la tarea en MB"
  type        = number
}

variable "desired_count" {
  description = "Cantidad de tareas encendidas (0 apaga el ambiente sin destruirlo)"
  type        = number
}

variable "log_retention_days" {
  description = "Días que se conservan los logs en CloudWatch"
  type        = number
}

variable "admin_username" {
  description = "Usuario del panel de administración"
  type        = string
  default     = "admin"
}
