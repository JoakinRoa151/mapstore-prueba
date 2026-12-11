# Entorno Docker de `mapstore-prueba`

## Propósito

Este repositorio contiene una instancia genérica de MapStore destinada a
pruebas y futuras personalizaciones. No incorpora lógica de negocio específica.

- MapStore2 base: `v2026.03.00`
- Node.js de construcción: `22.14.0`
- Java de construcción y ejecución: 17
- Ejecución soportada: Docker Compose

El código de producción requerido de MapStore2 está integrado en `MapStore2/`
como parte de este mismo repositorio. No es un submódulo y puede modificarse
directamente. Se excluyeron pruebas, documentación interna, flujos de CI,
plantillas de otros proyectos y alternativas de despliegue que no participan
en la construcción Docker de esta instancia.

## Estructura

```text
mapstore-prueba/
├── MapStore2/          # Motor frontend integrado requerido por la aplicación
├── js/                 # Entrada de la aplicación y futuros plugins
├── configs/            # Configuración de mapas y plugins
├── assets/             # Recursos gráficos personalizables
├── web/                # Empaquetado Java y configuración de GeoStore/proxy
├── docker/             # Entrada de MapStore y creación del esquema GeoStore
├── Dockerfile          # Construcción multietapa
├── compose.yaml        # MapStore y PostgreSQL/PostGIS
├── package.json        # Construcción del frontend
└── pom.xml             # Construcción del WAR
```

Las personalizaciones habituales, como botones, paneles, plugins, estilos y
configuraciones, deben comenzar en `js/`, `configs/` y `assets/`. El código de
`MapStore2/` puede modificarse cuando sea necesario cambiar el comportamiento
interno del framework.

## Preparación

Clonar normalmente, sin opciones de submódulos:

```bash
git clone <URL_DEL_REPOSITORIO>
cd mapstore-prueba
cp .env.example .env
```

Editar `.env` y reemplazar las contraseñas de ejemplo. Las credenciales no se
deben confirmar en Git.

## Construcción e inicio

```bash
docker compose up -d --build
```

Servicios publicados solamente en la interfaz local:

- MapStore: `http://localhost:8082/mapstore/`
- PostgreSQL/GeoStore: `localhost:5434`

Los puertos pueden cambiarse mediante `MAPSTORE_PORT` y `GEOSTORE_DB_PORT` en
`.env`.

## Operación

```bash
# Estado
docker compose ps

# Logs
docker compose logs -f mapstore

# Reconstruir después de modificar código
docker compose up -d --build

# Detener sin borrar datos
docker compose down
```

Los volúmenes `geostore_data` y `mapstore_data` conservan usuarios, mapas y
recursos. `docker compose down --volumes` también elimina esa información y
solo debe ejecutarse cuando se desee reiniciar completamente el entorno.

## GeoServer de pruebas

El catálogo inicial contiene el WMS del GeoServer indicado en el documento de
credenciales del entorno SIG. Como ese servidor no publica encabezados CORS,
las solicitudes se realizan mediante el proxy interno de MapStore y el host
está autorizado explícitamente en `web/src/main/resources/proxy.properties`.

No se almacenan credenciales de GeoServer en el código. El endpoint WMS público
y el acceso administrativo fueron comprobados por separado.

## Usuarios

GeoStore mantiene sus usuarios dentro del volumen PostgreSQL. Las cuentas de
prueba creadas en la instancia local no forman parte del repositorio ni quedan
expuestas en archivos versionados.

## Consideraciones de construcción

Docker construye el frontend y empaqueta el WAR; no
se requiere instalar Node.js, npm, Maven, Java ni PostgreSQL en el equipo
anfitrión. La primera construcción descarga las dependencias y puede tardar
varios minutos.

## Referencias

- [Documentación de proyectos MapStore](https://docs.mapstore.geosolutionsgroup.com/en/v2026.03.00/developer-guide/mapstore-projects/)
- [MapStore2 v2026.03.00](https://github.com/geosolutions-it/MapStore2/releases/tag/v2026.03.00)
