# Uso de inteligencia artificial generativa

**Herramienta:** Claude (Anthropic), en un proyecto de claude.ai con la letra del obligatorio y el material del curso cargados.

**Contextos de uso:**

- Tutoría: explicación de conceptos del curso y de las decisiones de diseño.
- Borradores de código y configuración: Dockerfiles, workflows de GitHub Actions, Terraform, colección de pruebas de Newman, función de la Lambda y scripts de apoyo.
- Análisis de resultados (Trivy, Semgrep, errores de Terraform y de los pipelines) y propuesta de remediaciones.
- Borradores de documentación (este directorio) a partir de lo realizado.

**Cómo se verificó lo generado.** Todo se ejecutó antes de entregarse: builds locales, `docker compose`, pruebas de integración, escaneos locales con las mismas
versiones del pipeline, `terraform validate` y `plan`, y despliegues reales en AWS. Cada cambio entró por pull request con los controles automáticos en verde.

**Errores de la IA detectados y corregidos** (ejemplos): cuentas de recursos de Terraform mal sumadas, hipótesis sobre fallas que no se confirmaron,
una expectativa errónea sobre Gitleaks, un cambio automático que duplicó una función por no ser idempotente, una consulta a ECR que devolvía `None`,
permisos del laboratorio que se asumieron sin probar la creación, y credenciales con demasiado alcance en los workflows. Detalle en `docs/lecciones-aprendidas.md`.

**Responsabilidad.** Las decisiones, la ejecución y la verificación son del autor, que puede explicar y reproducir cada pieza. No se compartieron claves de acceso con la herramienta.
