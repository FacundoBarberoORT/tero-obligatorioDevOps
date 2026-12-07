# Tero: DevOps

Marketplace de microservicios (tienda, carrito, checkout, órdenes y panel de administración) llevado de
`docker compose` en las máquinas de desarrollo a un despliegue reproducible en AWS, con pipelines,
controles de seguridad y observabilidad. La aplicación base es de la cátedra; el trabajo de este repositorio es todo lo que la rodea.

## Estructura

| Carpeta | Contenido |
|---|---|
| `src/` | Los 6 servicios: `ui`, `admin` y `checkout` (TypeScript), `catalog` y `orders` (Go), `cart` (Python) |
| `db/` | Imagen de la base: PostgreSQL sin root, con `init-db.sql` |
| `tests/integration/` | Colección de Postman para Newman |
| `infra/` | Terraform: base del ambiente, módulo `tero-app` y módulo `observabilidad` |
| `scripts/` | `tf.sh`: ejecuta Terraform en un contenedor de versión fija |
| `.github/workflows/` | `ci`, `security`, `deploy-environment`, `release` y `destruir` |
| `docs/` | Arquitectura y diagramas, decisiones, informe de seguridad y calidad, procedimientos, uso de IA y lecciones |

## Ejecutar localmente

Requisitos: Docker 24+ con Compose v2.

    cp .env.example .env     # completar los valores; .env no se versiona
    docker compose up --build

Tienda: http://localhost:8080 y administración: http://localhost:8081. La base y Redis no se publican al host.

## Variables de entorno (`.env`)

| Variable | Uso |
|---|---|
| `POSTGRES_PASSWORD` | Contraseña de la base |
| `ADMIN_USERNAME`, `ADMIN_PASSWORD` | Acceso al panel de administración |
| `ADMIN_JWT_SECRET` | Secreto de los tokens del panel |

`admin` se detiene si falta alguna: no hay valores por defecto en el código.

## Ambientes y despliegue en AWS

Hay tres ambientes (`dev`, `test` y `prod`). Cada uno corre en **una tarea de ECS Fargate con los 8 contenedores**
(ver `docs/decisiones.md`), detrás de un balanceador, con un estado de Terraform propio en S3.

Requisitos previos (una sola vez):

1. Un bucket de S3 para el estado de Terraform, con versionado y cifrado. Es el único recurso fuera de Terraform; su nombre va en `infra/backend.hcl`.
2. Secretos del repositorio `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY` y `AWS_SESSION_TOKEN` (las credenciales del laboratorio vencen en pocas horas).
3. Entornos de GitHub `dev`, `test` y `prod`; en `prod` con revisores obligatorios.

Desplegar: **Actions, Release, Run workflow**, y elegir hasta qué ambiente. Cada ambiente publica las imágenes
(construir, escanear con Trivy y subir a ECR), aplica Terraform y corre las pruebas de integración contra su dirección pública;
solo se promueve al siguiente si pasó. Para apagar un ambiente: **Actions, Destruir un ambiente**.
Los ambientes se encienden solo mientras se usan (el crédito del laboratorio es limitado).

## Controles de calidad y seguridad

En cada pull request: build de los 6 servicios, pruebas de integración, Gitleaks (secretos), Semgrep (SAST),
Trivy sobre las dependencias y Trivy sobre cada imagen. Si alguno falla, el pull request no se puede fusionar.
Informe y excepciones en `docs/seguridad-y-calidad.md`; procedimientos ante alarmas en `docs/runbooks.md`.

## Documentación

- `docs/arquitectura.md`: arquitectura, pipeline y estrategia de ramas (diagramas).
- `docs/decisiones.md`: decisiones de diseño y sus alternativas.
- `docs/seguridad-y-calidad.md`: informe de hallazgos, umbrales y excepciones.
- `docs/runbooks.md`: respuesta a las alarmas.
- `docs/uso-de-ia.md` y `docs/lecciones-aprendidas.md`.

La evidencia (capturas del tablero, de los pipelines y de los ambientes) se entrega junto al repositorio, en la carpeta `evidencia-entrega/`.

## Proyecto individual

Los pull requests se hacen entre dos cuentas propias (autora y revisora) para reproducir el flujo de revisión y la protección de la rama `main`.
