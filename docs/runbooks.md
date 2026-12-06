# Procedimientos de respuesta a alarmas

Cada ambiente (dev, test, prod) tiene dos alarmas. Cuando cambian de estado publican en un tema SNS y
una función Lambda deja el incidente como una línea JSON en el grupo `/aws/lambda/tero-<ambiente>-registrar-incidente`.

## tero-<ambiente>-destinos-no-sanos (disponibilidad)

- **Disparador:** el balanceador no tiene ningún destino sano durante 3 minutos seguidos. También salta
  si no hay datos. Puede saltar una vez al desplegar, mientras arranca la base.
- **Respuesta:**
  1. En ECS, abrir el servicio y mirar la pestaña Eventos: ¿la tarea se detuvo? ¿por qué?
  2. En CloudWatch, grupo `/tero/<ambiente>`, abrir el stream del contenedor que falla (`db`, `ui`, `admin`...).
  3. Si el fallo viene de una imagen nueva, volver a la etiqueta anterior con `terraform apply -var image_tag=<anterior>`.
  4. Si el servicio está apagado a propósito (`desired_count = 0`), es lo esperado.
  5. Confirmar que la alarma vuelve a OK y que el dashboard muestra un destino sano.

## tero-<ambiente>-cpu-alta (recursos)

- **Disparador:** CPU promedio de la tarea por encima del umbral del ambiente (85 en dev, 80 en test,
  70 en prod) durante 3 minutos.
- **Respuesta:**
  1. En el dashboard `tero-<ambiente>-operacion`, ver si hay un pico de pedidos.
  2. En los logs, buscar errores en bucle (consulta de abajo).
  3. Si la carga es legítima, subir `task_cpu` en `infra/envs/<ambiente>.tfvars` y aplicar.
  4. Confirmar que la alarma vuelve a OK.

## Consultas útiles (CloudWatch Logs Insights)

Errores de todos los contenedores:

    fields @timestamp, @logStream, @message
    | filter @message like /(?i)(error|panic|exception)/
    | sort @timestamp desc
    | limit 50

Solo un servicio, por ejemplo `catalog`:

    fields @timestamp, @message
    | filter @logStream like /^catalog\//
    | sort @timestamp desc
    | limit 50

Incidentes registrados por la Lambda (grupo `/aws/lambda/tero-<ambiente>-registrar-incidente`):

    fields @timestamp, alarma, estado, motivo
    | filter evento = "incidente"
    | sort @timestamp desc
