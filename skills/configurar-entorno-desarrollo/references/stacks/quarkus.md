# Quarkus

Java con arranque rápido y compilación nativa. Para IA, combínalo con `langchain4j.md`.

## devcontainer

- Features: las mismas de Java que `spring-boot.md` (feature `java` con `{{VERSION_JAVA}}`, `jdkDistro` `tem` e `installMaven: true`, entre common-utils y node en el orden).
- Montaje de la caché de Maven `~/.m2`: igual que en `spring-boot.md` (en el compose), con su `mkdir -p` en el `initializeCommand`.
- **Dev Services** (Quarkus arranca solo Postgres, Redis, Ollama… en contenedores) necesita Docker dentro del contenedor, que no va por defecto. Por defecto, los servicios van en el compose y Dev Services se desactiva (ver "AGENTS.md"). Si el usuario prefiere Dev Services, ofrécele la opción de `references/devcontainer.md` ("Docker dentro del contenedor"), con su aviso.
- Extensiones: `vscjava.vscode-java-pack`, `redhat.vscode-quarkus`, `redhat.vscode-yaml`.

## Generar la aplicación (dentro del contenedor)

Con el plugin de Maven. La versión es la clave `quarkus` de `versiones.sh`. El plugin crea una carpeta nueva, así que se genera en `/tmp` y se copia sin pisar (regla común de `devcontainer.md`):

```bash
cd /tmp && mvn io.quarkus.platform:quarkus-maven-plugin:{{VERSION_QUARKUS}}:create \
  -DprojectGroupId=com.example -DprojectArtifactId={{NOMBRE}} \
  -Dextensions='rest-jackson' \
  && rsync -a --ignore-existing /tmp/{{NOMBRE}}/ /workspace/
```

Extensiones habituales (IDs comprobados en code.quarkus.io):

- `rest-jackson` para APIs REST con JSON;
- `smallrye-openapi` para la documentación de la API;
- con Postgres, `hibernate-orm-panache,jdbc-postgresql`;
- con IA, `io.quarkiverse.langchain4j:quarkus-langchain4j-ollama` (o `-openai`).

## PWA

Quarkus aquí es backend: la PWA es del frontend que lo consuma.

## AGENTS.md

- **Comandos:** `./mvnw quarkus:dev` (modo desarrollo con recarga en caliente y Dev UI en `/q/dev-ui`), `./mvnw test` y `./mvnw package`.
- **Puerto por defecto:** 8080; los tests usan el 8081.
- **Servicios en desarrollo:** salvo que el usuario haya elegido Dev Services con Docker dentro del contenedor, apunta en AGENTS.md que hay que poner `quarkus.devservices.enabled=false` en `application.properties` al generar el proyecto. Sin Docker dentro, Dev Services fallaría al arrancar; con él, levantaría su propio Postgres o Redis además de los del compose. Menciónalo en el resumen como decisión tomada.
- **Convenciones:** inyección CDI por constructor, configuración en `application.properties`.

## Permisos en .claude/settings.json

`"Bash(./mvnw *)"`, `"Bash(mvn *)"`.

## .gitignore

La base común más: `target/`, `.idea/`, `*.iml`, `.quarkus/`.
