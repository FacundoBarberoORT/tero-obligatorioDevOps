output "ecr_repository_urls" {
  description = "URL de cada repositorio de imágenes, por servicio"
  value       = { for name, repo in aws_ecr_repository.service : name => repo.repository_url }
}

output "cluster_name" {
  description = "Nombre del clúster ECS del ambiente"
  value       = aws_ecs_cluster.main.name
}

output "alb_security_group_id" {
  description = "Grupo de seguridad del balanceador"
  value       = aws_security_group.alb.id
}

output "app_security_group_id" {
  description = "Grupo de seguridad de la tarea"
  value       = aws_security_group.app.id
}

output "vpc_id" {
  description = "VPC donde corren los recursos"
  value       = data.aws_vpc.default.id
}

output "subnet_ids" {
  description = "Subredes donde corren la tarea y el balanceador"
  value       = data.aws_subnets.default.ids
}

output "lab_role_arn" {
  description = "ARN del rol LabRole que usa la tarea"
  value       = data.aws_iam_role.lab.arn
}

output "app_url" {
  description = "Dirección de la tienda"
  value       = "http://${module.app.alb_dns_name}"
}

output "admin_url" {
  description = "Dirección del panel de administración"
  value       = "http://${module.app.alb_dns_name}:8081"
}

output "log_group_name" {
  description = "Grupo de CloudWatch con los logs de los contenedores"
  value       = module.app.log_group_name
}

output "secret_name" {
  description = "Secreto con las credenciales del ambiente"
  value       = module.app.secret_name
}

output "dashboard_url" {
  description = "Dirección del dashboard de operación en CloudWatch"
  value       = "https://${var.aws_region}.console.aws.amazon.com/cloudwatch/home?region=${var.aws_region}#dashboards:name=${module.observabilidad.dashboard_name}"
}

output "alarm_topic_arn" {
  description = "Tema SNS donde publican las alarmas"
  value       = module.observabilidad.alarm_topic_arn
}

output "incident_lambda_name" {
  description = "Función Lambda que registra los incidentes en formato JSON"
  value       = module.observabilidad.incident_lambda_name
}
