# mapstore-prueba

Instancia genérica y personalizable de MapStore, preparada para ejecutarse
exclusivamente mediante Docker Compose.

El código necesario de MapStore2 está integrado en este mismo repositorio. No
existen submódulos Git ni es necesario clonar otro repositorio para construir la
aplicación.

## Inicio rápido

```bash
cp .env.example .env
# Reemplazar las contraseñas de desarrollo en .env
docker compose up -d --build
```

La aplicación queda disponible por defecto en:

```text
http://localhost:8082/mapstore/
```

Comandos habituales:

```bash
docker compose ps
docker compose logs -f mapstore
docker compose down
```

Los datos de GeoStore se conservan en volúmenes Docker. El archivo `.env` no se
versiona.

La estructura y las instrucciones técnicas se describen en
[`README_LOCAL.md`](README_LOCAL.md).
