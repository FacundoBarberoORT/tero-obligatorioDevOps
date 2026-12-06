output "alb_dns_name" {
  description = "Nombre DNS público del balanceador"
  value       = aws_lb.main.dns_name
}

output "alb_arn_suffix" {
  description = "Sufijo del ARN del balanceador, para las métricas de CloudWatch"
  value       = aws_lb.main.arn_suffix
}

output "ui_target_group_arn_suffix" {
  description = "Sufijo del ARN del grupo de destino de la tienda, para las métricas de CloudWatch"
  value       = aws_lb_target_group.ui.arn_suffix
}

output "service_name" {
  description = "Nombre del servicio ECS"
  value       = aws_ecs_service.app.name
}

output "log_group_name" {
  description = "Grupo de CloudWatch donde se centralizan los logs de los 8 contenedores"
  value       = aws_cloudwatch_log_group.app.name
}

output "secret_name" {
  description = "Nombre del secreto con las credenciales del ambiente"
  value       = aws_secretsmanager_secret.app.name
}
