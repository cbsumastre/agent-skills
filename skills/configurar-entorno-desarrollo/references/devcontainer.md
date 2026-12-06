# Base común del devcontainer

Copia las plantillas de `assets/` a `.devcontainer/` y sustituye los marcadores `{{…}}`. Las líneas de comentario que solo contienen un marcador (`// {{FEATURES_DEL_STACK}}` en JSONC, `# {{SERVICIOS}}` en YAML) se sustituyen por su contenido o se borran si no hay nada.

| Plantilla | Destino |
| --- | --- |
| `assets/devcontainer.base.jsonc` | `.devcontainer/devcontainer.json` |
| `assets/docker-compose.yaml` | `.devcontainer/docker-compose.yaml` (o `compose.yaml`, según las preferencias) |
| `assets/servicios/<servicio>.yaml` | fragmentos dentro del compose (`references/servicios.md`) |
| `assets/Dockerfile` | `.devcontainer/Dockerfile` |
| `assets/post-create.sh` | `.devcontainer/post-create.sh` |

## Lo que no cambia nunca

Se repite en todos los proyectos; no lo cambies salvo que lo pida el usuario:

- **Compose siempre, en `.devcontainer/`.** El contenedor de desarrollo es el servicio `dev`, y los servicios (Postgres, Redis…) van en el mismo archivo. Se usa aunque no haya servicios: añadir uno después es añadir un bloque, sin migrar nada.
  - Si el usuario prefiere `compose.yaml`, renombra el archivo y cambia `dockerComposeFile` en `devcontainer.json`. No crees nunca los dos: si existen ambos, Docker usa `compose.yaml`.
  - `name:` fija el nombre del proyecto compose, para que los volúmenes no dependan del nombre de la carpeta.
- **Sin red del anfitrión ni socket de Docker.** Es la razón de usar compose:
  - **Red.** Con `--network=host`, en Docker Desktop (macOS) el "anfitrión" es la máquina virtual de Docker, no el Mac: ni la app se ve desde el navegador ni el contenedor ve lo que corre en el Mac. Con compose, los servicios se ven por su nombre (`postgres:5432`), VS Code reenvía los puertos de la app (igual en Linux y macOS) y el anfitrión se alcanza en `host.docker.internal`.
  - **Socket.** Montar el socket de Docker del anfitrión (docker-outside-of-docker) permite a cualquier proceso del contenedor, agentes incluidos, crear contenedores con acceso a todo el disco del anfitrión: es como ser root en la máquina. Por eso no va por defecto (ver "Docker dentro del contenedor").
- **Imagen y Dockerfile.** Imagen ligera (`debian:bookworm-slim` por defecto; Ubuntu u otra ligera si el stack lo pide) y Dockerfile propio con zona horaria (`{{ZONA_HORARIA}}`, nombre IANA de las preferencias), `python3` completo y opencode v2 con versión fijada.
- **Usuario y carpeta de trabajo.** Usuario `vscode`, proyecto montado en `/workspace` (`..:/workspace:cached` en el compose) y `workspaceFolder` `/workspace`.
- **Un volumen por proyecto para cada agente y para `gh`**, con nombre `<nombre>-<herramienta>-config`, declarados con `name:` en el compose:
  - **Claude Code:** `<nombre>-claude-config` en `/home/vscode/.claude`, más `CLAUDE_CONFIG_DIR=/home/vscode/.claude` en `environment`. Sin la variable, `~/.claude.json` (cuenta, MCPs personales, confianza por proyecto) queda fuera del volumen, se pierde al reconstruir y vuelve el onboarding (documentación oficial de devcontainers de Claude Code).
  - **GitHub CLI:** feature `github-cli` y `<nombre>-gh-config` en `/home/vscode/.config/gh`, para hacer `gh auth login` una vez por proyecto.
  - **opencode:** tres volúmenes (`-opencode-config`, `-opencode-data`, `-opencode-state`) en `~/.config/opencode`, `~/.local/share/opencode` y `~/.local/state/opencode`. Por proyecto: compartidos, dos contenedores abiertos escribirían a la vez en la misma base de datos de sesiones.
- **Quitar un agente por defecto** ("solo Claude", "solo opencode"). Quita todas sus piezas: las plantillas las dan por hecho, y un resto rompe el build, deja un volumen huérfano o instala un agente no deseado.
  - **Sin opencode:**
    - del Dockerfile, su bloque (`ARG OPENCODE_VERSION` y su `RUN`) y su mención en el comentario inicial;
    - del compose, sus tres montajes y sus tres volúmenes;
    - de `post-create.sh`, sus tres carpetas del `chown -R`. Deja el `chown` sin `-R` de `~/.config` (padre del volumen de `gh`); quita los de `~/.local…` si ningún otro volumen cuelga de ahí;
    - no generes `opencode.json`.
  - **Sin Claude Code:**
    - de `devcontainer.json`, la feature `claude-code` y las extensiones `anthropic.claude-code` y `growthjack.claude-code-usage`;
    - del compose, el montaje y el volumen `claude-config` y `CLAUDE_CONFIG_DIR`;
    - del Dockerfile, la mención a `claude-code` en el comentario inicial;
    - de `post-create.sh`, `/home/vscode/.claude` del `chown -R`;
    - no generes `CLAUDE.md`, `.claude/settings.json` ni `.mcp.json` (salvo con Copilot, que también lee `.mcp.json`), y quita `.claude/settings.local.json` del `.gitignore`;
    - en `{{AGENTES_SKILLS}}`, quita `claude-code`.
- **Features siempre presentes.** `common-utils` (usuario vscode, sin zsh), `node` (LTS de `versiones.sh`), `github-cli` y `claude-code` (salvo que se quite). Node va siempre porque lo necesitan Claude Code, `npx`, `npx skills`, los MCPs de tipo comando y los CLI de Codex y Copilot.
- **Orden de instalación.** `overrideFeatureInstallOrder`: `common-utils` primero, luego las del stack (java, go, rust…) y por último node.
- **Extensiones.** `anthropic.claude-code` siempre que esté Claude Code. Según las preferencias:
  - `growthjack.claude-code-usage` (por defecto, sí). Si no la quiere, quítala con su comentario.
  - **Tidy Tint (`cbsumastre-es.tidy-tint`)** (por defecto, sí). Si no la quiere, quítala con su comentario y no generes `.vscode/settings.json`. Si la quiere, el proyecto se abre ya tintado: `.vscode/settings.json` lleva `tidyTint.color` y sus `workbench.colorCustomizations`, generados con `scripts/color-tidy-tint.sh`, que las calcula igual que la extensión. Hace falta el script porque la extensión aún no aplica `tidyTint.color` al arrancar; cuando lo haga, bastará con esa clave y el script se podrá borrar. Si el archivo ya existe, conserva sus demás claves y sustituye solo `tidyTint.color` y las de color del script. Va en `.vscode/settings.json` (versionado, para que todos vean el mismo color) y no en `customizations.vscode.settings`, porque así vale también fuera del contenedor y es donde la extensión lee y escribe.
- **Post-create.** `postCreateCommand: "bash .devcontainer/post-create.sh"`.

Los agentes opcionales (Codex, Antigravity, Copilot) añaden sus bloques en `{{VOLUMENES_AGENTES}}`, `{{VOLUMENES_AGENTES_DECLARADOS}}`, `{{ENV_AGENTES}}` y `{{PASOS_AGENTES}}` (ver `references/agentes-cli.md`).

## Lo que corre en el anfitrión (Ollama…)

Desde el contenedor, el anfitrión es `host.docker.internal`. Docker Desktop (macOS) ya define ese nombre; en Linux lo añade `extra_hosts: ["host.docker.internal:host-gateway"]` de la plantilla.

En Linux, además, el servicio del anfitrión tiene que escuchar en algo más que `127.0.0.1`, porque el contenedor llega por el puente de Docker, no por loopback. Ollama, por ejemplo, escucha por defecto solo en `127.0.0.1:11434` (ver `references/ollama.md`). Díselo al usuario en el resumen cuando el proyecto use algo del anfitrión.

## Docker dentro del contenedor (opcional)

Para Testcontainers, Quarkus Dev Services, construir imágenes o gestionar contenedores desde VS Code. Solo si el usuario lo pide en el paso 2:

- feature `"ghcr.io/devcontainers/features/docker-outside-of-docker:1": {}` (monta el socket del anfitrión e instala el CLI y `docker compose`);
- extensión `ms-azuretools.vscode-containers` (Container Tools);
- en AGENTS.md, sección de entorno, el aviso: "El contenedor tiene acceso al Docker del anfitrión, que equivale a ser root en la máquina: no ejecutes contenedores ni imágenes que el usuario no haya pedido".

Avisa de lo que implica en la pregunta y en el resumen. Los bind mounts de los contenedores lanzados desde dentro los resuelve el Docker del anfitrión, donde `/workspace` no existe: esos contenedores deben usar volúmenes con nombre.

## Versiones

`scripts/versiones.sh` da los valores actuales. Esta tabla es el respaldo sin red; cada valor se comprobó en su fuente oficial el 2026-11-12. Si el script devuelve otra cosa, usa lo del script.

| Clave del script | Marcador o uso | Respaldo |
| --- | --- | --- |
| `opencode` | `{{VERSION_OPENCODE}}` en el Dockerfile | 2.2.7 |
| `node` | `{{VERSION_NODE}}` en la feature de node | 26 |
| `java` | `{{VERSION_JAVA}}` (feature de java y `javaVersion` de Initializr) | 25 |
| `spring-boot` | informativo (Initializr usa su versión por defecto) | 4.1.2 |
| `quarkus` | `{{VERSION_QUARKUS}}` (plugin de Maven al crear el proyecto) | 3.40.1.2 |
| `go` | `{{VERSION_GO}}` (feature de go) | 1.27.4 |
| `postgres`, `redis` | `{{VERSION_POSTGRES}}`, `{{VERSION_REDIS}}` (etiquetas `<N>-alpine` de los fragmentos de servicios) | 18, 8 |
| `codex`, `copilot` | `{{VERSION_CODEX}}`, `{{VERSION_COPILOT}}` en `post-create.sh` (ver `agentes-cli.md`) | 0.167.2, 1.0.109 |
| `playwright-mcp`, `playwright` | `{{VERSION_PLAYWRIGHT_MCP}}` en los archivos de MCPs y `{{VERSION_PLAYWRIGHT}}` en `post-create.sh` (ver abajo) | 0.0.85, 1.66.0-alpha-2026-11-09 |
| `skills` | `{{VERSION_SKILLS}}` en `post-create.sh` (ver `skills-recomendadas.md`) | 1.8.1 |
| `devcontainers-cli` | validación de `devcontainer.json` en el paso 6 de `SKILL.md` | 0.90.0 |

## Lo que depende del stack

Lo indica cada archivo de `references/stacks/`: features extra, montajes de cachés (`~/.m2`…), extensiones, pasos de `post-create.sh` y variables de entorno. Al combinar varios stacks, une las listas sin duplicados.

## Puertos

- **La app** (Vite, Spring, FastAPI…): VS Code detecta el puerto y lo reenvía al anfitrión (`http://localhost:<puerto>`). No hay que configurar nada.
- **Escuchar en todas las interfaces** solo hace falta si llega a la app algo de fuera del contenedor `dev` (otro servicio del compose). El reenvío de VS Code entra por dentro del contenedor.
- **Los servicios** (Postgres, Redis…) no publican puertos. Si el usuario quiere usarlos desde el anfitrión (un cliente gráfico de base de datos), añade en `{{FORWARD_PORTS}}`:

  ```jsonc
  // Servicios accesibles desde el anfitrión (clientes gráficos…), reenviados por VS Code
  "forwardPorts": ["postgres:5432"],
  ```

## Dos carpetas temporales distintas

- **`tmp/` del proyecto:** trabajo diario de los agentes (scripts de un solo uso, salidas, pruebas). Visible en el editor y sin versionar.
- **`/tmp` del sistema:** solo para generar la aplicación (ver abajo), porque algunos generadores se niegan a ejecutarse dentro de otro proyecto (`ng new` fuera de un workspace de Angular, por ejemplo), y `/workspace/tmp` está dentro.

## Generar la aplicación en una carpeta que ya tiene archivos

Dentro del contenedor, `/workspace` ya contiene `.devcontainer/`, AGENTS.md y el resto. Muchos generadores se niegan a escribir ahí, y otros ofrecen "borrar los archivos existentes", lo que destruiría lo generado por este skill. Para cualquier stack:

1. Si el generador admite una carpeta no vacía sin borrar nada (por ejemplo, "Ignore files and continue"), úsalo así.
2. Si no, genera en una carpeta temporal y copia sin pisar (`rsync` viene con common-utils):

   ```bash
   cd /tmp && <comando del generador> <nombre>-gen
   rsync -a --ignore-existing /tmp/<nombre>-gen/ /workspace/
   ```

3. Combina después el `.gitignore` del generador con la base de abajo, sin duplicar líneas.

## Montajes de cachés del anfitrión

Si un stack monta una caché del anfitrión (`~/.m2`…), el montaje va en `volumes:` del servicio `dev` (`{{MONTAJES_DEL_STACK}}`) con la ruta `${HOME}/.m2`, que compose resuelve en el anfitrión.

Si la carpeta no existe, Docker la crea como root y el usuario del anfitrión no puede escribir en ella. Por eso se crea antes con `initializeCommand`, que corre en el anfitrión. Sustituye `// {{INITIALIZE_COMMAND}}` por:

```jsonc
// Se ejecuta en el anfitrión: crea las carpetas de las cachés antes de que Docker las cree como root
"initializeCommand": "mkdir -p \"$HOME/.m2\"",
```

con una ruta por caché. Sin cachés ni otro uso (como el de Tauri), borra el marcador. No hagas `chown -R` sobre esas cachés en `post-create.sh`: cambiarías sus permisos en el anfitrión.

## Pasos de post-create.sh según lo elegido

- **MCP de Playwright**: instala el navegador que el MCP necesita, con exactamente la versión de Playwright del MCP fijado (clave `playwright` de `versiones.sh`); si no coinciden, el MCP busca otra revisión de Chromium y no la encuentra.

  ```bash
  echo "==> Instalando Chromium para el MCP de Playwright"
  # Misma versión de Playwright que usa @playwright/mcp@{{VERSION_PLAYWRIGHT_MCP}} (ver .mcp.json): si se
  # actualiza el MCP, hay que actualizar también esta (PLAYWRIGHT_MCP=<v> bash scripts/versiones.sh playwright).
  npx -y playwright@{{VERSION_PLAYWRIGHT}} install --with-deps chromium || true
  ```

- **Dependencias del proyecto**: no las instales si el código aún no existe. Si el stack lo pide, protege el paso: `[ -f package.json ] && npm install || true`.
- **Agentes opcionales** (`{{PASOS_AGENTES}}`): ver `references/agentes-cli.md`.
- **Skills extra** (`{{PASOS_SKILLS}}`): ver `references/skills-recomendadas.md`.

Cada paso lleva un `echo` delante y termina en `|| true`: si algo falla, el contenedor arranca igualmente y el usuario ve qué paso falló.

## .gitignore base

Todos los proyectos llevan esta base; cada stack añade solo lo suyo:

```gitignore
.env
.env.*
!.env.example
*.log
.DS_Store
.claude/settings.local.json
# Temporales de los agentes: se ignora el contenido, pero no .gitkeep, para que la carpeta exista al clonar
tmp/*
!tmp/.gitkeep
```

Los generadores (create-vite, create-next-app, Spring Initializr…) pueden pisar este `.gitignore` con el suyo: tras generar la app, combínalos sin duplicar líneas.

## Variables de entorno

Van en `environment` del servicio `dev` (`{{VARIABLES}}`), no en `remoteEnv`, para que las vea cualquier proceso del contenedor y no solo los terminales de VS Code.

- Ollama: ver `references/ollama.md`.
- Servicios: ver `references/servicios.md`.
- Claves del anfitrión (API keys): `NOMBRE: ${NOMBRE:-}`. Compose la toma del entorno del anfitrión al crear el contenedor, y la clave nunca se escribe en el repo.
- Si no hay variables, borra el marcador.
