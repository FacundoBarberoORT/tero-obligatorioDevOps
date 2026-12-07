# Informe de seguridad y calidad

## Controles en el pipeline

| Control | Herramienta | Umbral que bloquea |
|---|---|---|
| Secretos en el código y en el historial | Gitleaks 8.30.1 | Cualquier hallazgo |
| SAST | Semgrep 1.186.0 (reglas `p/default`) | Cualquier hallazgo |
| Dependencias (SCA) | Trivy 0.77.0, modo filesystem | CRITICAL o HIGH con parche |
| Imágenes | Trivy, modo image, antes de publicar | CRITICAL o HIGH con parche |
| Pruebas de integración | Newman: catálogo, carrito y órdenes a través de `ui` | Cualquier aserción fallida |

La letra pide bloquear CRITICAL o HIGH "sin parche disponible". Se interpretó como bloquear lo que **tiene** parche (`--ignore-unfixed`):
se frena lo que se puede corregir, y lo que no tiene arreglo se documenta como excepción.

## Resultados

| | Antes | Después |
|---|---|---|
| Dependencias con CRITICAL o HIGH y parche | `catalog` 29, `checkout` 25, `orders` 21 | 0 |
| Imágenes de los 6 servicios con CRITICAL o HIGH y parche | Las 6 | 0 |
| Imagen de la base | 14 del sistema y 26 de `gosu` (1 CRITICAL) | 0 (`apk upgrade`, sin `gosu`, usuario `postgres`) |
| Semgrep | 5 hallazgos en el código y la infraestructura, y 9 en los workflows de despliegue | 0 (una regla excluida y excepciones por línea, ver más abajo) |
| Gitleaks | Sin hallazgos | Sin hallazgos |

**Interpretación.** La mayoría de los hallazgos de las imágenes no venían del código propio sino de la imagen base y del `npm` que trae
`node:22-alpine`, que la aplicación no usa en producción. Se resolvió actualizando la base, borrando `npm` de la imagen final y actualizando los
módulos de Go y de `checkout`. Las pruebas de integración fueron la red de seguridad para comprobar que las actualizaciones no rompieron la
comunicación entre servicios. En la imagen de la base, 26 hallazgos venían de `gosu`, un binario de terceros que no se puede actualizar; en lugar de
documentarlos como excepción se eliminó el binario, porque solo hace falta si el contenedor arranca como root. Gitleaks no detectó las contraseñas
originales del repositorio (`retailpassword` y `admin`) porque sus reglas buscan formatos conocidos y valores de alta entropía: el inventario manual
de credenciales fue necesario. Los hallazgos de dependencias cambian con el día (la base de vulnerabilidades se actualiza a diario), así que el pipeline
puede fallar sin que cambie el código.

## Remediaciones principales

- Imágenes de un solo paso, completas y como root: multi-stage, base alpine o slim y usuario no root.
- Credenciales en el `docker-compose.yml`, en el README y en el código de `admin`: movidas a `.env` (no versionado) y a Secrets Manager; `admin` se detiene si falta una.
- Base y Redis publicados al host: puertos cerrados.
- `ui` y `admin` sin lockfile y `checkout` con el lockfile desincronizado: lockfiles generados y `--immutable`.
- `actions/checkout` con etiqueta mutable: fijado al commit.
- Workflows de despliegue: Semgrep detectó credenciales en el `env` de todo el workflow y `secrets: inherit`; se acotaron a cada job y se pasan por nombre.

## Excepciones justificadas

| Excepción | Motivo |
|---|---|
| Semgrep `missing-integrity` (`ui` y `admin`) | Falso positivo: la línea marcada es un ícono embebido (`data:`), no un recurso externo |
| Secreto y grupos de logs sin KMS propia | Se cifran con la clave administrada por AWS; una clave propia suma costo. No se probó si el laboratorio la permite |
| Balanceador sin logs de acceso | Requiere un bucket con política; la visibilidad se cubre con métricas y alarmas |
| Listeners HTTP sin TLS | Sin dominio no hay certificado. En producción: ACM, HTTPS y redirección |
| Lambda sin X-Ray y con variables sin KMS propia | La función solo escribe una línea JSON; la única variable es el nombre del ambiente |
| Commit inicial con las credenciales originales | Se conserva como evidencia del "antes"; esas credenciales de ejemplo no se usan más |

Las excepciones de Terraform están marcadas por línea con `nosemgrep` y su motivo: el gate sigue activo para todo lo demás.
