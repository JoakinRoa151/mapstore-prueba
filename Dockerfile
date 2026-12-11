# syntax=docker/dockerfile:1

# Construye el frontend personalizado sin depender de Node.js en el host.
FROM node:22.14.0-bookworm-slim AS frontend-builder

WORKDIR /workspace
COPY . .

RUN --mount=type=cache,target=/root/.npm npm ci --prefer-offline --no-audit --no-fund
RUN npm run lint
RUN npm run fe:build

# Empaqueta el frontend y el backend de GeoStore en el WAR de MapStore.
FROM maven:3.9-eclipse-temurin-17 AS war-builder

WORKDIR /workspace
COPY . .
COPY --from=frontend-builder /workspace/dist ./dist

RUN mvn --batch-mode --no-transfer-progress -DskipTests clean package

# Imagen de ejecución: Tomcat 11 y JDK 17, alineados con MapStore v2026.03.00.
FROM geosolutionsit/tomcat:11.0-jdk17-temurin-resolute

ARG UID=20000
ARG GID=20000
ARG UNAME=mapstore
ARG INITIAL_MEMORY=512m
ARG MAXIMUM_MEMORY=1024m

ENV CATALINA_BASE="${CATALINA_HOME}"
ENV MAPSTORE_WEBAPP_DST="${CATALINA_HOME}/webapps"
ENV DATA_DIR="${CATALINA_HOME}/datadir"
ENV JAVA_OPTS="-Xms${INITIAL_MEMORY} -Xmx${MAXIMUM_MEMORY} -Ddatadir.location=${CATALINA_HOME}/datadir"
ENV TERM=xterm

USER root

RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install --yes --no-install-recommends \
        postgresql-client \
        wget \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

COPY --from=war-builder /workspace/web/target/mapstore.war "${MAPSTORE_WEBAPP_DST}/mapstore.war"
COPY binary/tomcat/conf/server.xml "${CATALINA_BASE}/conf/server.xml"
COPY docker/mapstore-entrypoint.sh /usr/local/bin/mapstore-entrypoint

RUN chmod 0755 /usr/local/bin/mapstore-entrypoint \
    && mkdir -p "${DATA_DIR}" \
    && groupadd --gid "${GID}" "${UNAME}" \
    && useradd --system --create-home --uid "${UID}" --gid "${GID}" "${UNAME}" \
    && chown -R "${UID}:${GID}" "${CATALINA_BASE}"

USER ${UNAME}
WORKDIR ${CATALINA_BASE}

VOLUME ["${DATA_DIR}"]
EXPOSE 8080

ENTRYPOINT ["/usr/local/bin/mapstore-entrypoint"]
