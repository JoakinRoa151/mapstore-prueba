#!/usr/bin/env bash
set -Eeuo pipefail

: "${GEOSTORE_DB_HOST:?GEOSTORE_DB_HOST es obligatorio}"
: "${GEOSTORE_DB_PORT:?GEOSTORE_DB_PORT es obligatorio}"
: "${GEOSTORE_DB_NAME:?GEOSTORE_DB_NAME es obligatorio}"
: "${GEOSTORE_DB_USER:?GEOSTORE_DB_USER es obligatorio}"
: "${GEOSTORE_DB_PASSWORD:?GEOSTORE_DB_PASSWORD es obligatorio}"
: "${INITIAL_ADMIN_PASSWORD:?INITIAL_ADMIN_PASSWORD es obligatorio}"

case "${GEOSTORE_DB_PASSWORD}" in
    *$'\n'*|*$'\r'*)
        echo "GEOSTORE_DB_PASSWORD no puede contener saltos de línea" >&2
        exit 1
        ;;
esac

mkdir -p "${DATA_DIR}"
umask 077

cat > "${DATA_DIR}/geostore-datasource-ovr.properties" <<EOF
geostoreDataSource.driverClassName=org.postgresql.Driver
geostoreDataSource.url=jdbc:postgresql://${GEOSTORE_DB_HOST}:${GEOSTORE_DB_PORT}/${GEOSTORE_DB_NAME}
geostoreDataSource.username=${GEOSTORE_DB_USER}
geostoreDataSource.password=${GEOSTORE_DB_PASSWORD}
geostoreVendorAdapter.databasePlatform=org.hibernate.dialect.PostgreSQLDialect
geostoreEntityManagerFactory.jpaPropertyMap[hibernate.hbm2ddl.auto]=update
geostoreEntityManagerFactory.jpaPropertyMap[hibernate.default_schema]=geostore
geostoreVendorAdapter.generateDdl=true
geostoreVendorAdapter.showSql=false
EOF

echo "Esperando PostgreSQL en ${GEOSTORE_DB_HOST}:${GEOSTORE_DB_PORT}..."
until pg_isready \
    --host="${GEOSTORE_DB_HOST}" \
    --port="${GEOSTORE_DB_PORT}" \
    --username="${GEOSTORE_DB_USER}" \
    --dbname="${GEOSTORE_DB_NAME}" >/dev/null 2>&1; do
    sleep 2
done

echo "PostgreSQL disponible. Iniciando MapStore..."
exec catalina.sh run

