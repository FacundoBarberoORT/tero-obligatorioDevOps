locals {
  dashboard_name   = "${var.name_prefix}-operacion"
  metric_namespace = "Tero/${var.environment}"
}

# Tema donde publican las alarmas; la Lambda se suscribe
resource "aws_sns_topic" "alarmas" {
  name = "${var.name_prefix}-alarmas"
}

# Cuenta las líneas de error de los 8 contenedores como una métrica
resource "aws_cloudwatch_log_metric_filter" "errores" {
  name           = "${var.name_prefix}-errores"
  log_group_name = var.log_group_name
  pattern        = "?ERROR ?Error ?panic ?Exception ?FATAL"

  metric_transformation {
    name      = "ErroresEnLogs"
    namespace = local.metric_namespace
    value     = "1"
  }
}

# Alarma 1 (disponibilidad): ningún destino sano en el balanceador
resource "aws_cloudwatch_metric_alarm" "destinos_no_sanos" {
  alarm_name          = "${var.name_prefix}-destinos-no-sanos"
  alarm_description   = "Disponibilidad. Disparador: el balanceador no tiene destinos sanos durante 3 minutos seguidos (tambien si no hay datos). Respuesta: 1) ECS, servicio ${var.service_name}, pestana Eventos: ver si la tarea se detuvo y por que. 2) CloudWatch, grupo ${var.log_group_name}: leer el stream del contenedor que falla. 3) Si falla una imagen nueva, volver a la etiqueta anterior con terraform apply. 4) Confirmar que la alarma vuelve a OK. Detalle en docs/runbooks.md."
  namespace           = "AWS/ApplicationELB"
  metric_name         = "HealthyHostCount"
  statistic           = "Minimum"
  period              = 60
  evaluation_periods  = 3
  datapoints_to_alarm = 3
  threshold           = 1
  comparison_operator = "LessThanThreshold"
  treat_missing_data  = "breaching"

  dimensions = {
    LoadBalancer = var.alb_arn_suffix
    TargetGroup  = var.ui_target_group_arn_suffix
  }

  alarm_actions = [aws_sns_topic.alarmas.arn]
  ok_actions    = [aws_sns_topic.alarmas.arn]
}

# Alarma 2 (recursos): CPU alta en la tarea
resource "aws_cloudwatch_metric_alarm" "cpu_alta" {
  alarm_name          = "${var.name_prefix}-cpu-alta"
  alarm_description   = "Recursos. Disparador: CPU promedio de la tarea por encima de ${var.cpu_alarm_threshold} por ciento durante 3 minutos. Respuesta: 1) Dashboard ${local.dashboard_name}: ver si hay un pico de pedidos. 2) Logs del grupo ${var.log_group_name}: buscar errores en bucle. 3) Si la carga es legitima, subir task_cpu en el tfvars del ambiente y aplicar. 4) Confirmar que vuelve a OK. Detalle en docs/runbooks.md."
  namespace           = "AWS/ECS"
  metric_name         = "CPUUtilization"
  statistic           = "Average"
  period              = 60
  evaluation_periods  = 3
  datapoints_to_alarm = 3
  threshold           = var.cpu_alarm_threshold
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    ClusterName = var.cluster_name
    ServiceName = var.service_name
  }

  alarm_actions = [aws_sns_topic.alarmas.arn]
  ok_actions    = [aws_sns_topic.alarmas.arn]
}

resource "aws_cloudwatch_dashboard" "operacion" {
  dashboard_name = local.dashboard_name

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6
        properties = {
          title  = "Tarea ECS: CPU y memoria (%)"
          region = var.region
          view   = "timeSeries"
          stat   = "Average"
          period = 60
          metrics = [
            ["AWS/ECS", "CPUUtilization", "ClusterName", var.cluster_name, "ServiceName", var.service_name],
            ["AWS/ECS", "MemoryUtilization", "ClusterName", var.cluster_name, "ServiceName", var.service_name]
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6
        properties = {
          title  = "Balanceador: pedidos y errores 5xx"
          region = var.region
          view   = "timeSeries"
          stat   = "Sum"
          period = 60
          metrics = [
            ["AWS/ApplicationELB", "RequestCount", "LoadBalancer", var.alb_arn_suffix],
            ["AWS/ApplicationELB", "HTTPCode_Target_5XX_Count", "LoadBalancer", var.alb_arn_suffix]
          ]
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6
        properties = {
          title  = "Latencia de respuesta (segundos)"
          region = var.region
          view   = "timeSeries"
          stat   = "Average"
          period = 60
          metrics = [
            ["AWS/ApplicationELB", "TargetResponseTime", "LoadBalancer", var.alb_arn_suffix]
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 6
        width  = 12
        height = 6
        properties = {
          title  = "Destinos sanos y no sanos"
          region = var.region
          view   = "timeSeries"
          stat   = "Maximum"
          period = 60
          metrics = [
            ["AWS/ApplicationELB", "HealthyHostCount", "TargetGroup", var.ui_target_group_arn_suffix, "LoadBalancer", var.alb_arn_suffix],
            ["AWS/ApplicationELB", "UnHealthyHostCount", "TargetGroup", var.ui_target_group_arn_suffix, "LoadBalancer", var.alb_arn_suffix]
          ]
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 12
        width  = 24
        height = 5
        properties = {
          title  = "Errores detectados en los logs de los 8 contenedores"
          region = var.region
          view   = "timeSeries"
          stat   = "Sum"
          period = 60
          metrics = [
            [local.metric_namespace, "ErroresEnLogs"]
          ]
        }
      },
      {
        type   = "log"
        x      = 0
        y      = 17
        width  = 24
        height = 8
        properties = {
          title  = "Ultimas lineas con errores"
          region = var.region
          view   = "table"
          query  = "SOURCE '${var.log_group_name}' | fields @timestamp, @logStream, @message | filter @message like /(?i)(error|panic|exception)/ | sort @timestamp desc | limit 20"
        }
      }
    ]
  })
}
