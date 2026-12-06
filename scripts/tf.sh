#!/bin/sh
# Ejecuta Terraform dentro de un contenedor con versión fija.
exec docker run --rm -u "$(id -u):$(id -g)" \
  -e HOME=/tmp -e AWS_ACCESS_KEY_ID -e AWS_SECRET_ACCESS_KEY -e AWS_SESSION_TOKEN -e AWS_DEFAULT_REGION \
  -v "$PWD/infra":/infra -w /infra \
  "${TERRAFORM_IMAGE:-hashicorp/terraform:1.17.1}" "$@"
