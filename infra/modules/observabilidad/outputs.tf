output "dashboard_name" {
  description = "Nombre del dashboard de operación en CloudWatch"
  value       = aws_cloudwatch_dashboard.operacion.dashboard_name
}

output "alarm_topic_arn" {
  description = "Tema SNS donde publican las alarmas"
  value       = aws_sns_topic.alarmas.arn
}

output "incident_lambda_name" {
  description = "Función Lambda que registra los incidentes en formato JSON"
  value       = aws_lambda_function.registrar_incidente.function_name
}

output "incident_log_group" {
  description = "Grupo de logs donde la Lambda deja los incidentes"
  value       = aws_cloudwatch_log_group.lambda.name
}
