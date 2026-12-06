locals {
  services = ["catalog", "orders", "ui", "admin", "checkout", "cart", "db"]
  images   = { for s in local.services : s => "${var.registry}/${var.name_prefix}/${s}:${var.image_tag}" }
}

# Credenciales generadas por Terraform: no existen en el repositorio
resource "random_password" "postgres" {
  length  = 24
  special = false
}

resource "random_password" "admin" {
  length  = 20
  special = false
}

resource "random_password" "jwt" {
  length  = 48
  special = false
}

# Excepcion documentada: cifrado por defecto con la clave administrada de AWS; una clave KMS propia queda fuera de alcance (costo).
resource "aws_secretsmanager_secret" "app" { # nosemgrep: terraform.aws.security.aws-secretsmanager-secret-unencrypted.aws-secretsmanager-secret-unencrypted
  name                    = "${var.name_prefix}/app"
  description             = "Credenciales de Tero (${var.environment})"
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "app" {
  secret_id = aws_secretsmanager_secret.app.id
  secret_string = jsonencode({
    postgres_password = random_password.postgres.result
    admin_username    = var.admin_username
    admin_password    = random_password.admin.result
    admin_jwt_secret  = random_password.jwt.result
  })
}

# Excepcion documentada: cifrado por defecto con la clave administrada de AWS; una clave KMS propia queda fuera de alcance (costo).
resource "aws_cloudwatch_log_group" "app" { # nosemgrep: terraform.aws.security.aws-cloudwatch-log-group-unencrypted.aws-cloudwatch-log-group-unencrypted
  name              = "/tero/${var.environment}"
  retention_in_days = var.log_retention_days
}

# Una tarea con los 8 contenedores: se hablan por localhost
resource "aws_ecs_task_definition" "app" {
  family                   = var.name_prefix
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = tostring(var.task_cpu)
  memory                   = tostring(var.task_memory)
  execution_role_arn       = var.execution_role_arn
  task_role_arn            = var.execution_role_arn

  container_definitions = templatefile("${path.module}/containers.json.tftpl", {
    images     = local.images
    secret_arn = aws_secretsmanager_secret.app.arn
    log_group  = aws_cloudwatch_log_group.app.name
    region     = var.region
  })

  depends_on = [aws_secretsmanager_secret_version.app]
}

# Excepcion documentada: sin logs de acceso (requieren bucket con politica); la visibilidad se cubre con metricas y alarmas de CloudWatch.
resource "aws_lb" "main" { # nosemgrep: terraform.aws.security.aws-elb-access-logs-not-enabled.aws-elb-access-logs-not-enabled
  name               = var.name_prefix
  load_balancer_type = "application"
  security_groups    = [var.alb_security_group_id]
  subnets            = var.subnet_ids
}

resource "aws_lb_target_group" "ui" {
  name                 = "${var.name_prefix}-ui"
  port                 = 8080
  protocol             = "HTTP"
  target_type          = "ip"
  vpc_id               = var.vpc_id
  deregistration_delay = 10

  health_check {
    path                = "/"
    matcher             = "200"
    interval            = 30
    healthy_threshold   = 2
    unhealthy_threshold = 5
  }
}

resource "aws_lb_target_group" "admin" {
  name                 = "${var.name_prefix}-admin"
  port                 = 8081
  protocol             = "HTTP"
  target_type          = "ip"
  vpc_id               = var.vpc_id
  deregistration_delay = 10

  health_check {
    path                = "/"
    matcher             = "200"
    interval            = 30
    healthy_threshold   = 2
    unhealthy_threshold = 5
  }
}

# Excepcion documentada: sin dominio no hay certificado; el listener es HTTP. En produccion: ACM, HTTPS y redireccion.
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = 80
  protocol          = "HTTP" # nosemgrep: terraform.aws.security.insecure-load-balancer-tls-version.insecure-load-balancer-tls-version

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.ui.arn
  }
}

# Excepcion documentada: sin dominio no hay certificado; el listener es HTTP. En produccion: ACM, HTTPS y redireccion.
resource "aws_lb_listener" "admin" {
  load_balancer_arn = aws_lb.main.arn
  port              = 8081
  protocol          = "HTTP" # nosemgrep: terraform.aws.security.insecure-load-balancer-tls-version.insecure-load-balancer-tls-version

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.admin.arn
  }
}

resource "aws_ecs_service" "app" {
  name                              = var.name_prefix
  cluster                           = var.cluster_arn
  task_definition                   = aws_ecs_task_definition.app.arn
  desired_count                     = var.desired_count
  launch_type                       = "FARGATE"
  health_check_grace_period_seconds = 180

  network_configuration {
    subnets          = var.subnet_ids
    security_groups  = [var.app_security_group_id]
    assign_public_ip = true
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.ui.arn
    container_name   = "ui"
    container_port   = 8080
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.admin.arn
    container_name   = "admin"
    container_port   = 8081
  }

  depends_on = [aws_lb_listener.http, aws_lb_listener.admin]
}
