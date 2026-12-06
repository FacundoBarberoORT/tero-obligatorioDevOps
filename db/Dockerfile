FROM postgres:16-alpine
# Paquetes del sistema con parche publicado; gosu (binario de terceros) solo hace falta si arranca como root
RUN apk upgrade --no-cache \
 && rm -f /usr/local/bin/gosu
COPY init-db.sql /docker-entrypoint-initdb.d/init.sql
# Sin root: el contenedor arranca directamente como el usuario postgres
USER postgres
