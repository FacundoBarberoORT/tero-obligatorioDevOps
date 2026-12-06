data "archive_file" "registrar_incidente" {
  type        = "zip"
  source_file = "${path.module}/lambda/registrar_incidente.py"
  output_path = "${path.module}/lambda/registrar_incidente.zip"
}

# Excepcion documentada: cifrado por defecto con la clave administrada de AWS; una clave KMS propia queda fuera de alcance (costo).
# Excepcion documentada: cifrado por defecto con la clave administrada de AWS; una clave KMS propia queda fuera de alcance (costo). # nosemgrep: terraform.aws.security.aws-cloudwatch-log-group-unencrypted.aws-cloudwatch-log-group-unencrypted
resource "aws_cloudwatch_log_group" "lambda" { # nosemgrep: terraform.aws.security.aws-cloudwatch-log-group-unencrypted.aws-cloudwatch-log-group-unencrypted
  name              = "/aws/lambda/${var.name_prefix}-registrar-incidente"
  retention_in_days = var.log_retention_days
}

# Excepcion documentada: la funcion solo escribe una linea JSON en CloudWatch Logs; el trazado distribuido (X-Ray) no aporta y suma permisos y costo.
# Registra cada cambio de estado de las alarmas como una linea JSON # nosemgrep: terraform.aws.security.aws-lambda-x-ray-tracing-not-active.aws-lambda-x-ray-tracing-not-active
# Excepcion documentada: la funcion solo escribe una linea JSON en CloudWatch Logs; el trazado distribuido (X-Ray) no aporta y suma permisos y costo.
resource "aws_lambda_function" "registrar_incidente" { # nosemgrep: terraform.aws.security.aws-lambda-x-ray-tracing-not-active.aws-lambda-x-ray-tracing-not-active
  function_name    = "${var.name_prefix}-registrar-incidente"
  role             = var.lab_role_arn
  runtime          = "python3.12"
  handler          = "registrar_incidente.handler"
  filename         = data.archive_file.registrar_incidente.output_path
  source_code_hash = data.archive_file.registrar_incidente.output_base64sha256
  timeout          = 10
  # Excepcion documentada: la unica variable es el nombre del ambiente, no es un secreto; una clave KMS propia queda fuera de alcance (costo).
  memory_size = 128 # nosemgrep: terraform.aws.security.aws-lambda-environment-unencrypted.aws-lambda-environment-unencrypted

  # Excepcion documentada: la unica variable es el nombre del ambiente, no es un secreto; una clave KMS propia queda fuera de alcance (costo).
  environment { # nosemgrep: terraform.aws.security.aws-lambda-environment-unencrypted.aws-lambda-environment-unencrypted
    variables = {
      AMBIENTE = var.environment
    }
  }

  depends_on = [aws_cloudwatch_log_group.lambda]
}

resource "aws_lambda_permission" "sns" {
  statement_id  = "PermitirSNS"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.registrar_incidente.function_name
  principal     = "sns.amazonaws.com"
  source_arn    = aws_sns_topic.alarmas.arn
}

resource "aws_sns_topic_subscription" "lambda" {
  topic_arn = aws_sns_topic.alarmas.arn
  protocol  = "lambda"
  endpoint  = aws_lambda_function.registrar_incidente.arn
}
