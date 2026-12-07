# Decisiones de diseño

Cada decisión indica su fuente: **Letra** (lo pide el obligatorio), **Curso** (tema visto) o **Propia**.

| # | Decisión | Motivo | Alternativa | Fuente |
|---|---|---|---|---|
| 1 | Monorepo (`docs/adr/0001-monorepo.md`) | Proyecto individual: una sola configuración de protecciones y escaneos | Un repositorio por servicio y otro para la infraestructura | Propia |
| 2 | GitHub Flow con la rama `main` protegida | Equipo de una persona; flujo simple y revisable | Git Flow o trunk-based con feature flags | Letra y Curso (T02) |
| 3 | Imágenes multi-stage, base alpine o slim con tag fijo, usuario no root y `.dockerignore` | Menor tamaño y superficie de ataque; observación del auditor | Imágenes completas de un solo paso | Letra y Curso (T06) |
| 4 | Imagen de la base propia: `postgres:16-alpine` sin `gosu`, ejecutada como el usuario `postgres`, con `init-db.sql` | `gosu` es un binario de terceros con vulnerabilidades y solo hace falta si el contenedor arranca como root | Documentar el hallazgo como excepción | Letra (no root y gates) |
| 5 | Una tarea de ECS por ambiente con los 8 contenedores | Cloud Map y Service Connect están bloqueados en el laboratorio; los balanceadores internos no entran en el presupuesto | Un servicio por microservicio con descubrimiento de servicios | Propia (límites del laboratorio) |
| 6 | Base y Redis como contenedores de la tarea | Más simple y barato que RDS y ElastiCache; se pierden los datos al reiniciar | RDS y ElastiCache | Propia |
| 7 | Credenciales fuera del repositorio: `.env` local, Secrets Manager en AWS, `admin` sin valores por defecto | Observación del auditor | Variables en el compose | Letra y Curso (T07 y T09) |
| 8 | Quality gates: 0 secretos, 0 hallazgos de Semgrep, 0 CRITICAL o HIGH con parche en dependencias e imágenes, y pruebas de integración en verde | Ningún artefacto se promueve si no cumple | Umbral de cobertura, que no aplica con pocas pruebas | Letra (secciones 2, 4 y 5) |
| 9 | Excepciones de seguridad marcadas por línea con su motivo (`nosemgrep`) | El gate sigue activo para todo lo demás | Apagar reglas completas | Propia |
| 10 | Estado de Terraform en S3, uno por ambiente, con versionado y cifrado | Un cambio en dev no toca prod | Un solo estado con workspaces | Curso (T05) y Letra |
| 11 | Terraform se ejecuta en un contenedor de versión fija (`scripts/tf.sh`) | Misma versión en la máquina local y en el pipeline, sin acciones de terceros | Una acción de la comunidad para instalar Terraform | Propia |
| 12 | Observabilidad con CloudWatch: dashboard, 2 alarmas, filtro de errores y una Lambda que registra los incidentes en JSON | Métricas estándar sin costo extra; Prometheus y Grafana sumarían tareas | Prometheus, Grafana y Loki | Curso (T08 y T10) y Letra |
| 13 | Despliegue manual (`release`) con aprobación para prod; las credenciales del laboratorio se pasan como secretos del repositorio y cada job recibe solo las que usa | Presupuesto limitado y credenciales que vencen. No se evaluó OIDC: el laboratorio provee `LabRole` | Despliegue automático en cada merge | Propia |
| 14 | Los ambientes se apagan al terminar (workflow `destruir`) | Crédito limitado y no renovable | Dejar los ambientes encendidos | Propia |

## Qué cambiaría con más presupuesto y permisos

RDS y ElastiCache, un servicio por microservicio con descubrimiento de servicios, HTTPS con ACM y redirección, KMS propia, logs de acceso del balanceador, panel de administración restringido por IP y despliegue automático con OIDC.
