---
name: configurar-entorno-desarrollo
description: Crea y mantiene el entorno de un proyecto para VS Code - devcontainer con compose, agentes de código dentro (Claude Code, opencode, Codex, Antigravity CLI, Copilot CLI), AGENTS.md, MCPs, servicios (Postgres, Redis…) y skills extra (web, Java, Python, Go, Tauri). También prepara el repositorio antes de publicarlo en GitHub (proteger main, secrets, avisos de seguridad). Úsalo solo cuando el usuario pida, aunque no lo nombre, una de estas tres cosas - empezar un proyecto o montar su entorno ("empezamos proyecto", "nuevo proyecto con Vue y Postgres", "monta el entorno", "crea el devcontainer"); cambiar el devcontainer o lo que lleva ("añade Redis al devcontainer", "mete Codex", "actualiza el devcontainer", "revisa el entorno"); o preparar el repo para publicarlo en GitHub ("prepara el repo para GitHub", "protege main", "voy a hacer público el repo"). No lo uses para programar la app, instalar dependencias, Docker o despliegues fuera del devcontainer, CI, commits, push, pull requests ni dudas generales.
license: MIT
compatibility: Anfitrión Linux o macOS (en Windows, dentro de WSL) con git, curl, Docker y VS Code con la extensión Dev Containers. Escrito para cualquier agente compatible con Agent Skills.
metadata:
  author: cbsumastre
  version: "1.1.0"
---

# Entorno de proyecto con devcontainer

Este skill reproduce cómo monta el usuario sus proyectos y sirve durante toda su vida. Tiene tres modos:

- **Nuevo** (pasos 1 a 7): aún no hay devcontainer. Se ejecuta en el anfitrión y deja todo listo para "Reopen in Container". El código de la app (create-vite, Spring Initializr, `uv init`…) se genera después, dentro del contenedor, porque el anfitrión puede no tener Node, Java ni Python.
- **Ajuste** (`references/ajustar.md`): el devcontainer ya existe. Añade o cambia lo no previsto (agente, servicio, MCP, stack, skills, extensiones, versiones) y propone las convenciones que el skill ha incorporado desde entonces. Vale en el anfitrión o dentro del contenedor.
- **GitHub** (`references/github.md`): el usuario va a crear el repo en GitHub, hacerlo público o compartirlo. Asesora sobre proteger `main`, secrets, avisos de seguridad y archivos de comunidad, y aplica solo lo que acepte. No necesita devcontainer.

Los pasos 0 y 8 valen para todos los modos. Todo lo que se escribe para el usuario (archivos, comentarios, mensajes) va en español.

Cuando dice "pregunta", usa la herramienta de preguntas de tu agente si la tiene; si no, pregunta en texto. Las rutas `references/`, `assets/` y `scripts/` son relativas a la carpeta de este skill.

## Paso 0: ¿hay una versión nueva de este skill?

Nunca bloquea: si algo falla, sigue con el paso 1 sin comentarlo.

Solo si la carpeta del skill es un checkout de git (`git -C <carpeta del skill> rev-parse` funciona): ejecuta `git -C <carpeta> fetch -q` y `git -C <carpeta> status -sb`. Si va por detrás del remoto, avisa y ofrece `git -C <carpeta> pull`; si actualiza, vuelve a leer este archivo, porque las instrucciones pueden haber cambiado.

Si no es un checkout, no compruebes nada: exigiría descargar y ejecutar un paquete de npm en cada uso solo para un aviso.

## Paso 1: detectar el modo

Si el usuario pide preparar el repo para GitHub (proteger `main`, secrets, hacerlo público…), es el modo GitHub: sigue `references/github.md` en lugar de los pasos 2 a 7, haya o no devcontainer.

Si no, ejecuta `ls -la`, `git status 2>/dev/null`, `git config user.name` y `git config user.email`. Si falta el nombre o el email de git, apúntalo: se pregunta en el paso 2 (o en el mensaje único del modo ajuste) y se configura en el paso 5.

- **Ya existe `.devcontainer/`:** modo ajuste. Sigue `references/ajustar.md` en lugar de los pasos 2 a 7. No regeneres nada desde las plantillas: el usuario puede haber cambiado esos archivos a mano.
- **Si no:** modo nuevo; sigue con el paso 2.
  - Si ya hay código (`package.json`, `pom.xml`…), no lo toques: deduce de él el stack en vez de preguntarlo y omite en el paso 7 el comando para generar la app.
  - Si ya existen archivos que este skill genera (`AGENTS.md`, `CLAUDE.md`, `.gitignore`, `.mcp.json`…), no los pises: en el paso 4, fusiónalos conservando todo lo del usuario y añadiendo solo las secciones o claves que falten. Si algo choca (otra convención de commits, por ejemplo), pregunta en el paso 2.

## Paso 2: preguntar lo que falte, en un solo mensaje

Lee antes `references/skills-recomendadas.md` (lo necesitas para la pregunta de skills). Pregunta junto, en dos bloques, lo que el usuario no haya dicho ya (por ejemplo, en los argumentos). Cada punto lleva un valor por defecto para que responda rápido.

**Proyecto:**

1. **Nombre del proyecto** (por defecto, el de la carpeta en minúsculas y con guiones). Se usa en `name` del devcontainer y del compose y en los volúmenes `<nombre>-claude-config`…
2. **Qué es el proyecto**, en una o dos frases, para la descripción de AGENTS.md.
3. **Stack**, que puede ser una combinación:
   - frontend: Vue o React con Vite, Nuxt, Next.js, Astro, Angular, Expo;
   - backend: Node (también con un frontend sin framework), Spring Boot (con o sin Vaadin), Quarkus, Python con FastAPI, Go;
   - escritorio: Tauri;
   - IA: LangChain4j, u otra librería de IA en Python o Node.
4. **Agentes del contenedor**: Claude Code y opencode por defecto; además, Codex, Antigravity CLI o GitHub Copilot CLI. Se puede quitar cualquiera de los dos por defecto ("solo opencode"). Si nombra un solo agente, confirma si es en lugar de los de por defecto o además.
5. **Servicios**: ninguno (por defecto), Postgres, Redis, otro.
6. **MCPs**: ninguno, Playwright, Vaadin. Propón Vaadin por defecto si el stack incluye Vaadin.
7. **¿Usa Ollama?** Solo si el stack incluye IA; si es que sí, qué modelos.
8. **Cómo prueba la app**, solo con Expo: Expo Go (por defecto), development build o web.
9. **Skills extra** (diseño, frontend, testing, base de datos…): propón los de `references/skills-recomendadas.md` que encajen con el stack, pregunta si quiere alguno que ya conozca (`owner/repo`, con el skill concreto o todos, o una URL de GitHub) y ofrece buscar otros en vivo. Por defecto, los recomendados para su stack.
10. **Extensiones de VS Code extra**, además de las del stack.
11. **¿Docker dentro del contenedor?** Por defecto, no. Hace falta para Testcontainers, Quarkus Dev Services o construir imágenes. Proponlo solo si el stack lo sugiere, avisando en una línea de que equivale a dar root en el anfitrión (`references/devcontainer.md`).

**Preferencias** (todas con valor por defecto; basta con "ok"):

12. **Zona horaria**: `Europe/Madrid` (nombre IANA, como `America/Mexico_City` o `UTC`).
13. **Idioma del código**: identificadores en inglés y comentarios en español.
14. **Modelo de Claude Code** en `.claude/settings.json`: `opusplan`, otro o no fijarlo. Solo si está Claude Code.
15. **Extensión de uso de Claude Code** (`growthjack.claude-code-usage`, uso y límites en la barra de estado): sí. Solo si está Claude Code.
16. **PWA**: sí. Solo si hay frontend web (no en Tauri ni en backends).
17. **Tidy Tint**: sí, con color aleatorio. Tiñe las barras de VS Code para distinguir la ventana de cada proyecto. **Color**: un favorito de la extensión (Tomato Red, Orange, Yellow, Green, Teal, Blue, Purple, Pink), un hex (`#2f6fd6`) o aleatorio.
18. **Nombre del archivo compose**: `docker-compose.yaml` (o `compose.yaml`).
19. **Nombre y email para git**, solo si faltan (paso 1). Sin valor por defecto: firmarán sus commits. Pregunta también el **alcance**: solo este repositorio (por defecto) o global en esta máquina.

Todo lo que una referencia diga que hay que preguntar entra en este único mensaje: no abras otra ronda más adelante, salvo la búsqueda en vivo de skills si la pide.

## Paso 3: leer las referencias y consultar versiones

Lee siempre `references/devcontainer.md` (base común, compose, cómo combinar plantillas y generar la app en una carpeta con archivos) y `references/agentes.md` (AGENTS.md, CLAUDE.md, `.claude/settings.json` y MCPs).

Según lo elegido:

- `references/agentes-cli.md`: Codex, Antigravity o Copilot.
- `references/servicios.md`: servicios.
- `references/ollama.md`: Ollama.
- `references/stacks/<archivo>` por cada stack: `web-vite.md` (Vue o React con Vite), `nuxt.md`, `nextjs.md`, `astro.md`, `angular.md`, `expo.md`, `node.md` (Node sin frontend o con uno sin framework), `spring-boot.md` (con o sin Vaadin), `quarkus.md`, `langchain4j.md` (junto con Spring Boot o Quarkus), `python-fastapi.md`, `go.md`, `tauri.md`.

Si el stack no tiene referencia, adapta la base común con el mismo criterio: features oficiales de devcontainer, extensiones del ecosistema y comandos estándar, comprobados en su documentación.

Después ejecuta `bash scripts/versiones.sh` desde la carpeta del skill: imprime la última versión estable de cada herramienta que fijan las plantillas. Usa esos valores, nunca versiones de memoria. Si una sale vacía (sin red), usa el respaldo de `references/devcontainer.md` y dilo en el resumen.

## Paso 4: generar los archivos

```text
.devcontainer/
├── docker-compose.yaml # desde assets/docker-compose.yaml + servicios (assets/servicios/), agentes y stack
├── Dockerfile          # desde assets/Dockerfile
├── devcontainer.json   # desde assets/devcontainer.base.jsonc + bloques del stack
└── post-create.sh      # desde assets/post-create.sh + pasos del stack, agentes y skills
.claude/
└── settings.json
AGENTS.md               # instrucciones para todos los agentes
CLAUDE.md               # importa AGENTS.md y añade lo específico de Claude Code
.mcp.json               # si hay MCPs (Claude Code y Copilot)
opencode.json           # si hay MCPs
.codex/config.toml      # si hay MCPs y se eligió Codex
.agents/mcp_config.json # si hay MCPs y se eligió Antigravity
.gitignore
.vscode/settings.json   # si se instala Tidy Tint (ver abajo)
tmp/.gitkeep            # carpeta de temporales de los agentes (ver abajo)
```

`.vscode/settings.json`: solo con Tidy Tint. Genéralo con `bash scripts/color-tidy-tint.sh <color>` desde la carpeta del skill (`<color>`: favorito, hex o `aleatorio`), no a mano; el motivo y cómo fusionarlo si ya existe están en `references/devcontainer.md`.

`tmp/`: temporales de los agentes dentro del proyecto, a la vista del usuario, en lugar de `/tmp`. Git ignora su contenido pero versiona `tmp/.gitkeep`, para que exista al clonar. Contenido de `tmp/.gitkeep`:

```text
Carpeta de archivos temporales de los agentes de código (scripts, salidas, pruebas sueltas).
Su contenido no se versiona y se puede vaciar en cualquier momento.
```

Mantén el estilo de las plantillas: comentarios en español que explican el porqué de cada decisión no obvia, útiles cuando el usuario vuelve meses después.

## Paso 5: git

- Si no hay repositorio, `git init -b main`.
- Si faltaba la identidad de git, configúrala con los valores y el alcance elegidos:
  - **Solo este repositorio** (por defecto): `git config user.name "<nombre>"` y `git config user.email "<email>"`. Queda en `.git/config`: vale dentro del contenedor y sobrevive a reconstruirlo.
  - **Global**: `git config --global user.name "<nombre>"` y `git config --global user.email "<email>"`, en el anfitrión; VS Code copia su `~/.gitconfig` a cada devcontainer. Si el skill corre dentro de un contenedor (existe `/.dockerenv` o `REMOTE_CONTAINERS`), ese `~/.gitconfig` se pierde al reconstruir: configúralo en el repositorio y recomienda hacerlo global en el anfitrión.
- No hagas `git add` ni `git commit`: los commits los hace siempre el usuario.

## Paso 6: comprobar

- `bash -n .devcontainer/post-create.sh` y `chmod +x .devcontainer/post-create.sh`.
- **JSON** (`.claude/settings.json`, `.vscode/settings.json`, `.mcp.json`, `opencode.json`, `.agents/mcp_config.json`): `jq . <archivo>`, o si no hay, `python3 -m json.tool <archivo>` o `node -e 'JSON.parse(require("fs").readFileSync(process.argv[1]))' <archivo>`. Sin ninguna, a ojo.
- **TOML** (`.codex/config.toml`): `python3 -c 'import tomllib,sys; tomllib.load(open(sys.argv[1],"rb"))' <archivo>` con Python 3.11 o superior; si no, a ojo.
- **Compose**: `docker compose -f .devcontainer/docker-compose.yaml config -q` (sintaxis y referencias a volúmenes; Docker es requisito del anfitrión).
- **`devcontainer.json`** (JSONC): con `npx`, `npx -y @devcontainers/cli@<versión> read-configuration --workspace-folder .`, con la versión `devcontainers-cli` de `versiones.sh`. Si no, a ojo: comas, llaves y que cada feature de `overrideFeatureInstallOrder` exista en `features`.
- **Marcadores**: que no quede ninguno sin rellenar (`grep -rn '{{' .`).

## Paso 7: resumen final

Termina con un resumen breve:

- archivos creados (y fusionados);
- versiones usadas, indicando cuáles salieron del respaldo;
- decisiones que has tomado por tu cuenta, para que las revise;
- avisos de las referencias: Antigravity sin versión fijada, Ollama en un anfitrión Linux, Docker dentro del contenedor, lo marcado como **pendiente de probar**…;
- con Tidy Tint, su color (`tidyTint.color`), que se cambia con "Tidy Tint: Change Color";
- siguientes pasos:
  1. "Dev Containers: Reopen in Container" en VS Code. Los servicios arrancan solos con el contenedor.
  2. `gh auth login` en el terminal del contenedor.
  3. Iniciar sesión en cada agente elegido; para los que no son Claude Code ni opencode, ver `references/agentes-cli.md`.
  4. El comando para generar la aplicación dentro del contenedor (de la referencia del stack).
  5. Tras generarla, combinar su `.gitignore` con el de este skill: los generadores pueden pisarlo (`references/devcontainer.md`).
  6. Con skills extra, versionar `skills-lock.json` tras la primera creación del contenedor.
  7. Actualizar los comandos de AGENTS.md cuando exista el código, si ha cambiado algo.
  8. Para decidir por dónde empezar a construir, pedir "planifica el proyecto" (skill `planificar-proyecto`, si lo tiene instalado): deja el mapa, las decisiones y la primera rebanada en `plan/`.
  9. Antes de publicar en GitHub, pedir "prepara el repo para GitHub" para proteger `main`, guardar los secrets y activar los avisos de seguridad.

## Paso 8: aprender de esta ejecución

Si el usuario corrigió algo que el skill hizo mal o no previó (un valor por defecto, un archivo, un paso que faltaba…), propón al final cómo incorporarlo, siguiendo `references/aprender.md`. Si no hubo correcciones, omite este paso sin mencionarlo.
