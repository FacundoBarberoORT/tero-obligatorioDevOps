# Lecciones aprendidas

1. **Un build reproducible falla en voz alta.** `yarn install --immutable` detectó un lockfile desincronizado que el `yarn install` común ocultaba; `ui` y `admin` no tenían lockfile.
2. **Un secreto no es solo el compose.** `admin` traía contraseñas por defecto escritas en el código: limpiar el compose no alcanzaba. Ahora se detiene si falta una credencial.
3. **Las herramientas tienen límites y hay que conocerlos.** Gitleaks no detectó contraseñas simples; el inventario manual fue necesario.
4. **Los escaneos de seguridad dependen del día.** La base de vulnerabilidades cambia a diario; un pipeline puede pasar hoy y fallar mañana sin cambios de código.
5. **Probar la creación de permisos, no solo la lectura.** Listar Cloud Map funcionaba y crear un namespace estaba bloqueado; eso obligó a rediseñar el despliegue (una tarea con 8 contenedores).
6. **Los cambios automáticos tienen que ser idempotentes.** Un `sed` que insertaba código duplicó una función al ejecutarse dos veces.
7. **Renombrar un recurso de Terraform puede romper el apply.** Pasar una regla a `for_each` provocó `Duplicate`; se evita con un bloque `moved`.
8. **Excepciones por línea y con motivo.** Mantienen activo el gate; apagar reglas completas lo debilita.
9. **El presupuesto es un requisito de diseño.** Levantar, probar, capturar evidencia y destruir; los ambientes no se dejan encendidos.
10. **Una falla intermitente sin causa conocida existe.** El carrito respondió 500 una vez en CI y no se reprodujo; se documentó sin inventar una explicación.
11. **Verificar lo que propone la IA.** Varias hipótesis y cuentas propuestas no se sostuvieron al ejecutarlas.
12. **Los secretos de los workflows se acotan por job.** Semgrep detectó credenciales a nivel de workflow y `secrets: inherit`; se pasan por nombre y solo al job que las usa.
13. **Una imagen oficial también trae dependencias de terceros.** La imagen de Postgres incluye `gosu`, con vulnerabilidades que no se pueden actualizar; si el contenedor no arranca como root, el binario sobra y se elimina.
