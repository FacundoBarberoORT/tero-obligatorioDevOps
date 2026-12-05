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
