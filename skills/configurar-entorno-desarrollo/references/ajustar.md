# Modo ajuste: proyectos que ya tienen el entorno

El proyecto ya se creó, con este skill o a mano, y el usuario quiere añadir o cambiar algo: un agente, un servicio, un MCP, un stack, skills extra, extensiones, versiones… Además, el skill ha podido incorporar convenciones nuevas desde que se creó el proyecto, así que **siempre** se proponen también esos ajustes.

La regla de oro: **el proyecto es del usuario**. Sus archivos pueden tener cambios hechos a mano después de generarlos. Edita con cambios mínimos; no regeneres un archivo desde la plantilla ni borres lo que no reconozcas.

## 1. Inventario (solo lectura)

Lee lo que exista, para no preguntar lo que ya se sabe:

- `.devcontainer/devcontainer.json`, `docker-compose.yaml` (o `compose.yaml`), `Dockerfile` y `post-create.sh`: features, versiones, montajes, variables, extensiones y zona horaria. Si `devcontainer.json` tiene `runArgs` con `--network=host` o la feature `docker-outside-of-docker`, el proyecto es anterior a compose (ver la auditoría).
- `AGENTS.md`, `CLAUDE.md` y `.claude/settings.json`.
- Los archivos de MCPs: `.mcp.json`, `opencode.json`, `.codex/config.toml` y `.agents/mcp_config.json`.
- Un `docker-compose.yaml` o `compose.yaml` en la raíz (servicios de los entornos anteriores a compose), `.gitignore` y `skills-lock.json`.
- Los manifiestos del código: `package.json`, `pom.xml`, `build.gradle`, `pyproject.toml`, `go.mod`, `src-tauri/`…

De ahí se deducen el stack, los agentes instalados, los servicios, los MCPs, la zona horaria y las versiones fijadas. Si algo no encaja con ninguna referencia (un servicio o una feature que el skill no conoce), es personalización del usuario: se respeta y no se toca.

## 2. Auditoría

Ejecuta `bash scripts/versiones.sh` desde la carpeta del skill y compara el proyecto con estas convenciones. Cada una lleva su motivo, para que el usuario pueda decidir con criterio.

Las preferencias del paso 2 de `SKILL.md` (zona horaria, modelo de Claude, extensión de uso, PWA, Tidy Tint, nombre del archivo compose) son del usuario: lo que tenga el proyecto se respeta y no se propone cambiarlo.

| Convención | Por qué | Detalle en |
| --- | --- | --- |
| Existe `tmp/.gitkeep`, y `.gitignore` tiene `tmp/*` y `!tmp/.gitkeep`; AGENTS.md tiene la sección "Archivos temporales" | Que los agentes tengan un sitio para temporales dentro del proyecto, sin ensuciarlo | `SKILL.md` (paso 4), `agentes.md` |
| Devcontainer con compose (`dockerComposeFile`), sin `--network=host` ni `docker-outside-of-docker` (salvo que el usuario lo pidiera para Testcontainers o Dev Services) | La red del host no funciona en macOS y el socket de Docker da root en el anfitrión. **Riesgo alto**: ver "Migrar a compose" | `devcontainer.md` |
| Junto al volumen de Claude Code, `CLAUDE_CONFIG_DIR=/home/vscode/.claude` (en `environment` del compose o, en entornos anteriores, en `containerEnv`) | Sin la variable, `~/.claude.json` se pierde al reconstruir y vuelve el onboarding | `devcontainer.md` |
| Feature `github-cli` y volumen `<nombre>-gh-config` en `/home/vscode/.config/gh` | `gh` disponible para todos los agentes, con el login conservado | `devcontainer.md` |
| `git config user.name` y `user.email` tienen valor | Los commits del usuario necesitan identidad; si falta, se pregunta y se configura como en el paso 5 de `SKILL.md` | `SKILL.md` |
| `.gitignore` incluye la base común | Evita subir `.env`, logs o ajustes locales | `devcontainer.md` |
| `anthropic.claude-code` presente si está Claude Code; si hay Docker dentro del contenedor, `ms-azuretools.vscode-containers` en lugar de `ms-azuretools.vscode-docker` | Container Tools sustituye a la extensión de Docker | `devcontainer.md` |
| Si el proyecto tiene `cbsumastre-es.tidy-tint`, `.vscode/settings.json` tiene `tidyTint.color` y sus `workbench.colorCustomizations` | Que cada ventana del proyecto se distinga por su color sin configurarlo a mano. Si falta, pregunta el color (por defecto aleatorio) en el mensaje único y genéralo con `scripts/color-tidy-tint.sh`; si ya tiene uno, no lo cambies. Si el proyecto no tiene la extensión, no la propongas: el usuario pudo rechazarla al crearlo | `devcontainer.md`, `SKILL.md` (paso 4) |
| No existen a la vez `docker-compose.yaml` y `compose.yaml` en la misma carpeta | Si existen los dos, `docker compose` usa `compose.yaml` y el otro se ignora sin avisar: hay que unificarlos | `devcontainer.md` |
| opencode con volúmenes por proyecto, no bind mounts a `~/.opencode-devcontainer` | Compartidos, dos contenedores abiertos escriben a la vez en la misma base de datos de sesiones. Al migrar se pierden el login y las sesiones guardadas en el anfitrión: avísalo | `devcontainer.md` |
| Skills de terceros restaurados desde `skills-lock.json` (`experimental_install --frozen-lockfile`) y sus carpetas en `.gitignore`; sin `skills update` en `post-create.sh` | Que crear el contenedor no cambie archivos versionados ni actualice skills sin pedirlo | `skills-recomendadas.md` |
| MCP de Playwright con versión fijada, y el navegador de `post-create.sh` con la versión de Playwright de ese MCP | Con `@latest`, el MCP y el navegador dejan de coincidir y el MCP no encuentra el navegador | `devcontainer.md`, `agentes.md` |
| Versiones fijadas no muy por detrás de `versiones.sh` (opencode, node, Codex, Copilot, `skills` y Playwright en `post-create.sh`, MCP de Playwright, imágenes de los servicios) | Correcciones de seguridad y novedades | `devcontainer.md` (tabla de versiones) |
| Cada agente instalado tiene su archivo de MCPs, con los mismos servidores que los demás | Que todos los agentes vean las mismas herramientas | `agentes.md` |
| Los volúmenes de login de los agentes opcionales y sus variables (`CODEX_HOME`, `COPILOT_HOME`) | Que el login sobreviva a reconstruir | `agentes-cli.md` |
| AGENTS.md tiene las secciones de la plantilla (Entorno, Comandos, Convenciones, Archivos temporales, Publicar en GitHub, Commits) | Que cualquier agente tenga el mismo contexto | `agentes.md` |

Sobre las versiones:

- **Versiones mayores** (Node, Postgres, Redis): propón el cambio, pero avisa de que puede romper cosas. Postgres en concreto exige migrar los datos del volumen, porque una versión mayor nueva no lee los datos de la anterior.
- **Versiones menores** (opencode, Codex, Copilot, `skills`): normalmente es seguro actualizarlas.
- **MCP de Playwright:** se actualiza junto con la versión de Playwright de `post-create.sh` (`PLAYWRIGHT_MCP=<v> bash scripts/versiones.sh playwright`), nunca uno sin el otro.

## Migrar a compose

Para proyectos creados con la versión anterior del skill (`--network=host`, `docker-outside-of-docker`, servicios en un `docker-compose.yaml` de la raíz). Es un cambio grande: proponlo con sus consecuencias y aplícalo solo si el usuario lo acepta.

1. Crea `.devcontainer/docker-compose.yaml` desde `assets/docker-compose.yaml`, con el mismo `name:` que tuviera el compose de la raíz (si no tenía, el nombre del proyecto) y los mismos nombres de volúmenes de login (`<nombre>-claude-config`…). Así Claude Code, `gh` y los agentes opcionales conservan el login.
2. Mueve los servicios del compose de la raíz al nuevo, declarando sus volúmenes con el nombre real que tienen ahora (`name: "<proyecto compose antiguo>_postgres-data"`; compruébalo con `docker volume ls` en el anfitrión). Así Docker reutiliza los mismos volúmenes y se conservan los datos de Postgres y Redis. Quita sus `ports:` (`servicios.md`) y borra el compose de la raíz con `git rm`.
3. En `devcontainer.json`: `build`, `workspaceMount`, `runArgs`, `mounts`, `containerEnv`, `remote.autoForwardPorts` y `otherPortsAttributes` se sustituyen por `dockerComposeFile`, `service` y `shutdownAction`; montajes y variables pasan al compose; `docker-outside-of-docker` y Container Tools se quitan, salvo que el usuario quiera Docker dentro del contenedor.
4. opencode pasa a volúmenes por proyecto: quita sus bind mounts y sus carpetas del `initializeCommand`. Avisa de que habrá que volver a iniciar sesión, y de que las sesiones antiguas siguen en `~/.opencode-devcontainer/` del anfitrión, por si las quiere conservar.
5. Variables: las URLs de servicios pasan de `localhost` a su nombre (`postgres:5432`), y Ollama a `host.docker.internal` (`ollama.md`, incluida la configuración del anfitrión en Linux).
6. En AGENTS.md: la sección de entorno según la plantilla nueva (`agentes.md`), sin `docker compose up -d`. En `.claude/settings.json`, quita los permisos de `docker compose`.

Antes de reconstruir, recomienda parar los servicios antiguos desde el anfitrión (`docker compose down` en la raíz, **sin `-v`**, que borraría los datos).

## 3. Una sola pregunta

En un único mensaje:

1. Lo que entiendes que pide el usuario, con los datos que falten. Por ejemplo, para añadir Ollama, qué modelos usa; para un agente nuevo, si lo quiere con API key o con login interactivo; para skills, los recomendados para su stack, si quiere alguno que ya conozca y si busca otros en vivo (`skills-recomendadas.md`).
2. Los ajustes que propone la auditoría, numerados, cada uno con su motivo en una línea. Por defecto, propón aplicar los que no tienen riesgo (`tmp/`, `CLAUDE_CONFIG_DIR`, `.gitignore`, extensiones) y deja a elección del usuario los que cambian versiones mayores.

Si la auditoría no encuentra nada, dilo en una línea y no hagas más preguntas de las necesarias.

## 4. Aplicar los cambios

Lee las referencias que correspondan a cada cambio (`agentes-cli.md` para un agente, `servicios.md` para un servicio, `stacks/<stack>.md` para un stack, `skills-recomendadas.md` para skills) y aplícalas sobre lo que existe:

- **Ediciones mínimas.** Añade el bloque nuevo junto a los de su tipo (una feature con las features, un montaje con los montajes…), con el mismo estilo de comentarios.
- **Coherencia entre archivos.** Un cambio arrastra otros:
  - **Agente nuevo:** montaje, volumen y variables en el compose, pasos en `post-create.sh`, su archivo de MCPs con los servidores que ya tengan los demás, y `-a` en el paso de skills de `post-create.sh` si lo hay.
  - **MCP nuevo:** en el archivo de cada agente instalado, más `enabledMcpjsonServers` en `.claude/settings.json`.
  - **Stack nuevo:** features y orden de instalación, extensiones, `post-create.sh`, permisos, `.gitignore`, y en AGENTS.md el stack, los comandos, las convenciones y la PWA si es web. Para generar su código dentro del proyecto existente, aplica la regla común de `devcontainer.md` (generar en `/tmp` y copiar sin pisar), y avisa si choca con una estructura que ya existe.
  - **Servicio nuevo:** su fragmento en el compose de `.devcontainer/` (`servicios.md`), sus variables en `environment` del servicio `dev`, la sección de entorno de AGENTS.md y, si el stack lo usa, la dependencia (por ejemplo, `data-jpa,postgresql` en Spring).
- **Lo que no reconozcas, no lo toques.** Si un cambio pisaría una personalización (por ejemplo, el usuario cambió la imagen base), pregunta antes.

## 5. Comprobar

Las mismas comprobaciones del paso 6 de `SKILL.md`, sobre los archivos que hayas tocado.

## 6. Resumen

- Qué ha cambiado, archivo por archivo, en pocas líneas.
- Qué ajustes de la auditoría quedaron sin aplicar, para que el usuario los tenga en cuenta.
- Qué tiene que hacer el usuario:
  - **"Dev Containers: Rebuild Container"**, si cambiaron `devcontainer.json`, `Dockerfile` o `post-create.sh`. Si el skill se ejecutó dentro del contenedor, los cambios no se aplican hasta reconstruirlo.
  - el login de un agente nuevo (`agentes-cli.md`);
  - si se migró a compose, parar antes los servicios antiguos (ver "Migrar a compose");
  - generar el código del stack nuevo, si aplica.
- Sin commits: los hace el usuario.

Después, el paso 8 de `SKILL.md` (aprender), como en el modo nuevo.
