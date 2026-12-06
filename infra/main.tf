data "aws_caller_identity" "current" {}

locals {
  name_prefix = "tero-${var.environment}"
  registry    = "${data.aws_caller_identity.current.account_id}.dkr.ecr.${var.aws_region}.amazonaws.com"
  azs         = [for z in ["a", "b", "c"] : "${var.aws_region}${z}"]
}

# Red existente: VPC por defecto de la cuenta del laboratorio
data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }

  filter {
    name   = "availability-zone"
    values = local.azs
  }
}

# Rol que provee AWS Academy para ejecutar las tareas
data "aws_iam_role" "lab" {
  name = "LabRole"
}

# Un repositorio de imágenes por servicio y por ambiente
resource "aws_ecr_repository" "service" {
  for_each = toset(var.services)

  name                 = "${local.name_prefix}/${each.key}"
  image_tag_mutability = "IMMUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }
}

resource "aws_ecs_cluster" "main" {
  name = local.name_prefix
}

# Balanceador: recibe HTTP desde internet (tienda en el 80, administracion en el 8081)
resource "aws_security_group" "alb" {
  name        = "${local.name_prefix}-alb"
  description = "Balanceador: entrada HTTP desde internet"
  vpc_id      = data.aws_vpc.default.id
}

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id
  description       = "HTTP desde internet"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "alb_admin" {
  security_group_id = aws_security_group.alb.id
  description       = "Panel de administracion desde internet"
  ip_protocol       = "tcp"
  from_port         = 8081
  to_port           = 8081
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "alb_all" {
  security_group_id = aws_security_group.alb.id
  description       = "Salida libre"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

# Tarea: solo recibe trafico del balanceador. Los contenedores de la tarea
# se hablan por localhost, por eso no hay reglas entre ellos.
resource "aws_security_group" "app" {
  name        = "${local.name_prefix}-app"
  description = "Contenedores de Tero: trafico solo del balanceador y entre si"
  vpc_id      = data.aws_vpc.default.id
}

resource "aws_vpc_security_group_ingress_rule" "app_from_alb" {
  for_each = toset(["8080", "8081"])

  security_group_id            = aws_security_group.app.id
  description                  = "Trafico del balanceador, puerto ${each.key}"
  referenced_security_group_id = aws_security_group.alb.id
  ip_protocol                  = "tcp"
  from_port                    = tonumber(each.key)
  to_port                      = tonumber(each.key)
}

resource "aws_vpc_security_group_egress_rule" "app_all" {
  security_group_id = aws_security_group.app.id
  description       = "Salida libre para descargar imagenes"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

# Aplicación: una tarea con los 8 contenedores, balanceador y credenciales
module "app" {
  source = "./modules/tero-app"

  name_prefix           = local.name_prefix
  environment           = var.environment
  region                = var.aws_region
  cluster_arn           = aws_ecs_cluster.main.arn
  vpc_id                = data.aws_vpc.default.id
  subnet_ids            = data.aws_subnets.default.ids
  app_security_group_id = aws_security_group.app.id
  alb_security_group_id = aws_security_group.alb.id
  execution_role_arn    = data.aws_iam_role.lab.arn
  registry              = local.registry
  image_tag             = var.image_tag
  task_cpu              = var.task_cpu
  task_memory           = var.task_memory
  desired_count         = var.desired_count
  log_retention_days    = var.log_retention_days
}

# Observabilidad: dashboard, alarmas y Lambda que registra los incidentes
module "observabilidad" {
  source = "./modules/observabilidad"

  name_prefix                = local.name_prefix
  environment                = var.environment
  region                     = var.aws_region
  cluster_name               = aws_ecs_cluster.main.name
  service_name               = module.app.service_name
  alb_arn_suffix             = module.app.alb_arn_suffix
  ui_target_group_arn_suffix = module.app.ui_target_group_arn_suffix
  log_group_name             = module.app.log_group_name
  lab_role_arn               = data.aws_iam_role.lab.arn
  cpu_alarm_threshold        = var.cpu_alarm_threshold
  log_retention_days         = var.log_retention_days
}
