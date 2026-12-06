# Servicios (Postgres, Redis…)

Los servicios van en el mismo compose que el contenedor de desarrollo, `.devcontainer/docker-compose.yaml` (`references/devcontainer.md`). VS Code los levanta junto con el contenedor al hacer "Reopen in Container" y los para al cerrar la ventana: no hace falta `docker compose up`.

## Cómo se añaden

Cada servicio tiene un fragmento en `assets/servicios/`:

| Servicio | Fragmento | Host y puerto desde `dev` |
| --- | --- | --- |
| Postgres | `assets/servicios/postgres.yaml` | `postgres:5432` |
| Redis | `assets/servicios/redis.yaml` | `redis:6379` |

1. Copia el bloque del servicio (sin las líneas de comentario del principio) en `services:`, en lugar de `# {{SERVICIOS}}`, con la misma sangría que `dev`.
2. Añade su volumen en `volumes:`, en lugar de `# {{VOLUMENES_SERVICIOS}}`, con el `name:` que indica el fragmento (`<nombre>_postgres-data`). Es el nombre que daba Docker a ese volumen en los entornos anteriores a compose: fijarlo conserva los datos al migrar y no depende de cómo calcule VS Code el nombre del proyecto compose.
3. Sustituye `{{VERSION_POSTGRES}}` / `{{VERSION_REDIS}}` (claves `postgres` y `redis` de `versiones.sh`) y `{{NOMBRE_BD}}`: el nombre del proyecto con `_` en lugar de `-` (`mi-app` → `mi_app`), porque los guiones obligarían a entrecomillar el nombre en SQL.

Para otro servicio que no tenga fragmento, busca la imagen oficial y su configuración en su documentación, y sigue las mismas reglas.

## Reglas

- **Volúmenes con nombre para los datos**, no carpetas del proyecto: los datos de una base de datos no se versionan y así sobreviven a reconstruir el contenedor.
- **Sin `ports:`.** El contenedor `dev` ve cada servicio por su nombre en la red del proyecto. Publicar puertos en el anfitrión chocaría con un Postgres o un Redis instalado en la máquina y los expondría sin necesidad. Si el usuario quiere conectarse desde el anfitrión (un cliente gráfico), se reenvían con `"forwardPorts": ["postgres:5432"]` en `devcontainer.json` (`references/devcontainer.md`, "Puertos").
- **`healthcheck`** en cada servicio: deja ver con `docker ps` en el anfitrión si el servicio está listo, y permite añadir `depends_on` con `condition: service_healthy` si algún día otro servicio depende de él.
- **Credenciales de desarrollo** (`dev`/`dev`): solo para local. No metas nunca secretos reales en el compose.

## Variables de entorno

Añádelas en `environment` del servicio `dev` (`# {{VARIABLES}}`) según el stack:

- Postgres con Spring Boot: `SPRING_DATASOURCE_URL: jdbc:postgresql://postgres:5432/{{NOMBRE_BD}}`, `SPRING_DATASOURCE_USERNAME: dev`, `SPRING_DATASOURCE_PASSWORD: dev`.
- Postgres con Quarkus: `QUARKUS_DATASOURCE_JDBC_URL: jdbc:postgresql://postgres:5432/{{NOMBRE_BD}}`, `QUARKUS_DATASOURCE_USERNAME: dev`, `QUARKUS_DATASOURCE_PASSWORD: dev`.
- Postgres con Node, Python o Go: `DATABASE_URL: postgresql://dev:dev@postgres:5432/{{NOMBRE_BD}}`.
- Redis: `REDIS_URL: redis://redis:6379` (con Spring, `SPRING_DATA_REDIS_HOST: redis`).

## AGENTS.md

En la sección de entorno, documenta cada servicio con su host y puerto, y que arranca solo con el contenedor. Por ejemplo: "Postgres en `postgres:5432` (base de datos `mi_app`, usuario y contraseña `dev`) y Redis en `redis:6379`, definidos en `.devcontainer/docker-compose.yaml`. Arrancan con el contenedor; dentro de él no hay Docker para gestionarlos (se reinician con 'Dev Containers: Rebuild Container' o desde el Docker del anfitrión)."
