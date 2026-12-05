terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0, < 7.0"
    }
  }

  # Configuración parcial: el bucket y la clave del estado se pasan en terraform init
  backend "s3" {}
}
