# Entorno local de `mapstore-prueba`

## Estado actual

Este directorio contiene un proyecto estándar de MapStore generado para las
pruebas y futuras personalizaciones de SVAR.

- Proyecto: `mapstore-prueba`
- Versión del proyecto: `1.0.0`
- Versión base de MapStore2: `v2026.03.00`
- Node.js mínimo: 22
- Node.js utilizado al crear y validar el proyecto: `v22.14.0`
- Java utilizado: OpenJDK 17

El subdirectorio `MapStore2/` es un submódulo Git fijado a la versión indicada.
No se deben realizar cambios propios de SVAR dentro de ese submódulo.

## Estructura relevante

```text
mapstore-prueba/
├── MapStore2/          # Framework original, administrado como submódulo
├── js/                 # Código React y personalizaciones propias
├── configs/            # Configuración de la aplicación y sus plugins
├── assets/             # Recursos gráficos propios, cuando se incorporen
├── web/                # Configuración del backend Java del proyecto
├── docker/             # Recursos Docker entregados por la plantilla oficial
├── package.json        # Scripts y dependencias del proyecto
└── pom.xml             # Construcción Java/Maven
```

Los cambios de SVAR deberían implementarse fuera de `MapStore2/`,
principalmente en `js/`, `configs/`, `assets/` y en los archivos de
configuración del proyecto.

## Preparación del repositorio

Al clonar este proyecto en otro equipo se debe incluir el submódulo:

```bash
git clone --recursive <URL_DEL_REPOSITORIO>
```

Si el repositorio ya fue clonado sin el submódulo:

```bash
git submodule update --init --recursive
```

Después se instalan las dependencias:

```bash
npm install
```

## Comandos de desarrollo

### Validar el código propio

```bash
npm run lint
```

### Compilar solamente el frontend

```bash
npm run fe:build
```

El resultado se genera en `dist/`. Este directorio es temporal y está excluido
del control de versiones.

### Levantar solamente el servidor de desarrollo frontend

```bash
npm run fe:start
```

El frontend queda disponible normalmente en `http://localhost:8081`. Sin el
backend Java algunas operaciones de usuarios, recursos y persistencia de
MapStore no estarán disponibles.

### Levantar la aplicación completa

```bash
export INITIAL_ADMIN_PASSWORD='<CLAVE_LOCAL_SEGURA>'
npm start
```

El comando completo requiere Maven. Construye y levanta el backend Java en el
puerto 8080 y el frontend de desarrollo en el puerto 8081. La clave del usuario
administrador debe proporcionarse como variable de entorno y no debe quedar
registrada en el repositorio.

## Validaciones realizadas

Durante la creación inicial se ejecutaron correctamente:

```bash
npm install
npm run lint
npm run fe:build
npm run fe:start
```

La compilación muestra advertencias de tamaño de recursos y dependencias
obsoletas provenientes del árbol oficial de MapStore2, pero finaliza sin
errores. El servidor frontend fue comprobado mediante una solicitud local a
`http://127.0.0.1:8081/`, que respondió con estado HTTP 200, y posteriormente
fue detenido.

## Requisito pendiente del equipo local

Maven no se encontraba instalado al momento de preparar el proyecto. Por esta
razón todavía no se ha ejecutado `npm start` ni se ha validado el backend Java
en este equipo.

## Próximos pasos sugeridos

1. Instalar Maven y validar el inicio completo del proyecto.
2. Definir el repositorio Git remoto de `mapstore-prueba`.
3. Configurar PostgreSQL para la base interna de GeoStore.
4. Configurar la conexión con GeoServer de pruebas.
5. Definir el mecanismo de autenticación institucional.
6. Crear la primera personalización visual de SVAR fuera del submódulo.
7. Incorporar progresivamente el consumo de la API SVAR.

## Referencias

- [Creación de proyectos MapStore](https://docs.mapstore.geosolutionsgroup.com/en/v2026.03.00/developer-guide/project-creation-script/)
- [Organización de proyectos MapStore](https://docs.mapstore.geosolutionsgroup.com/en/v2026.03.00/developer-guide/mapstore-projects/)
- [Versión MapStore2 v2026.03.00](https://github.com/geosolutions-it/MapStore2/releases/tag/v2026.03.00)

