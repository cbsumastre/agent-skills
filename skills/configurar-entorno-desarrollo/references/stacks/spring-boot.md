# Spring Boot (con o sin Vaadin)

Sin Vaadin, para APIs y backends; con Vaadin, para aplicaciones web completas en Java. Si además usa LangChain4j, lee también `langchain4j.md`.

**Testcontainers:** si el usuario quiere tests de integración con Testcontainers, necesitan Docker dentro del contenedor, que no va por defecto. Propón los servicios del compose para desarrollo y, solo si insiste en Testcontainers, la opción de `references/devcontainer.md` ("Docker dentro del contenedor") con su aviso.

## devcontainer

- Features (antes de node en `features` y en `overrideFeatureInstallOrder`). La versión es la LTS de `versiones.sh` (clave `java`):

  ```jsonc
  "ghcr.io/devcontainers/features/java:1": {
    "version": "{{VERSION_JAVA}}",
    "jdkDistro": "tem",
    "installMaven": true
  },
  ```

  Y en el orden: `"ghcr.io/devcontainers/features/java"` entre common-utils y node.
- Montaje de la caché de Maven, compartida con el anfitrión, en `volumes:` del servicio `dev` del compose (`{{MONTAJES_DEL_STACK}}`), y `$HOME/.m2` en el `mkdir -p` del `initializeCommand` (`references/devcontainer.md`, "Montajes de cachés del anfitrión"):

  ```yaml
  # Caché de Maven compartida con la máquina anfitriona
  - ${HOME}/.m2:/home/vscode/.m2
  ```

  En post-create, no hagas `chown -R` sobre `~/.m2`: es del anfitrión.
- Extensiones: `vscjava.vscode-java-pack` (ya incluye el soporte de Java y Maven), `vmware.vscode-boot-dev-pack`, `redhat.vscode-yaml`.
- MCP: propón `vaadin` por defecto si lleva Vaadin.

Vaadin descarga su propio Node para el frontend, pero el Node de la feature sigue haciendo falta para los agentes y los MCPs.

## Generar la aplicación (dentro del contenedor)

Con Spring Initializr:

```bash
curl -fsSL https://start.spring.io/starter.zip \
  -d type=maven-project -d javaVersion={{VERSION_JAVA}} \
  -d dependencies=<dependencias> \
  -d name={{NOMBRE}} -d artifactId={{NOMBRE}} -o app.zip \
  && unzip -o app.zip -x .gitignore && rm app.zip
```

- **Dependencias** (IDs comprobados en los metadatos de Initializr):
  - sin Vaadin: `web,validation,actuator,devtools`;
  - con Vaadin: `vaadin,devtools`;
  - si hay servicios, añade `data-jpa,postgresql` (Postgres) o `data-redis` (Redis).
- **`-x .gitignore`**: se excluye del `unzip` para no pisar el del proyecto. `-f` hace que `curl` falle ante un error HTTP en vez de guardar el mensaje de error como `app.zip`.
- **Con Vaadin**: también se puede descargar desde start.vaadin.com; en ese caso sigue la regla común de "carpeta con archivos" de `devcontainer.md` y combina su `.gitignore` con el tuyo.

## PWA

- **Sin Vaadin** (API): la PWA es del frontend que la consuma, no de este proyecto.
- **Con Vaadin**, si el usuario quiere PWA (preferencias del paso 2; por defecto, sí): añade este bloque a la sección PWA de AGENTS.md:

  ```markdown
  La aplicación es una PWA. En Vaadin se activa con la anotación `@PWA(name = "...", shortName = "...")` en la clase que implementa `AppShellConfigurator`, con el icono en `src/main/resources/META-INF/resources/icons/icon.png`. Comprobar la instalación y el modo offline en modo producción (`./mvnw -Pproduction package`), no en desarrollo.
  ```

## AGENTS.md

- **Comandos:** `./mvnw spring-boot:run` (o `mvn` si no hay wrapper), `./mvnw test` y `./mvnw package`. Con Vaadin, el build de producción es `./mvnw -Pproduction package`.
- **Puerto por defecto:** 8080. VS Code lo reenvía al detectarlo: `http://localhost:8080` en el anfitrión.
- **Convenciones:**
  - inyección por constructor;
  - configuración en `application.properties` (o `.yml`, el que use el proyecto);
  - con Vaadin, vistas en un paquete `views`.

## Permisos en .claude/settings.json

`"Bash(./mvnw *)"`, `"Bash(mvn *)"`.

## .gitignore

La base común (`references/devcontainer.md`) más: `target/`, `.idea/`, `*.iml`, `.vscode/*` (salvo `!.vscode/extensions.json` si existe). Con Vaadin, además: `node_modules/`, `src/main/frontend/generated/`, `src/main/bundles/`, `vite.generated.ts`.
