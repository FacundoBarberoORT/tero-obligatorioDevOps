output "alb_dns_name" {
  description = "Nombre DNS público del balanceador"
  value       = aws_lb.main.dns_name
}

output "log_group_name" {
  description = "Grupo de CloudWatch donde se centralizan los logs de los 8 contenedores"
  value       = aws_cloudwatch_log_group.app.name
}

output "secret_name" {
  description = "Nombre del secreto con las credenciales del ambiente"
  value       = aws_secretsmanager_secret.app.name
}
