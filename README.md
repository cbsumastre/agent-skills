<p align="center">
  <img src="docs/logo.svg" alt="Logo de agent-skills: un robot sonriente con una chispa" width="140">
</p>

<h1 align="center">🧰 agent-skills</h1>

<p align="center">
  <strong>Mi caja de herramientas personal para agentes de código</strong> 🤖✨<br>
  Escribo cada habilidad una vez y la uso en todos mis agentes y en todos mis proyectos.
</p>

<p align="center">
  <a href="https://agentskills.io"><img alt="Estándar" src="https://img.shields.io/badge/est%C3%A1ndar-Agent%20Skills-7c3aed"></a>
  <img alt="Idioma" src="https://img.shields.io/badge/idioma-espa%C3%B1ol-ec4899">
  <img alt="Agentes" src="https://img.shields.io/badge/agentes-5%20compatibles-22c55e">
  <a href="LICENSE"><img alt="Licencia" src="https://img.shields.io/badge/licencia-MIT-3b82f6"></a>
</p>

> 🇬🇧 **In English:** this is a personal collection of [Agent Skills](https://agentskills.io) for coding agents (Claude Code, opencode, Codex, Antigravity CLI, GitHub Copilot and any agent that supports the standard). Skills and docs are written in Spanish, but agents understand them in any language. `configurar-entorno-desarrollo` sets up and maintains a VS Code devcontainer with coding agents, MCP servers and services (Postgres, Redis…) for many stacks; `planificar-proyecto` and `implementar-plan` plan a project in vertical slices with decision records (a `plan/` folder) and then build it task by task. Install with `npx skills add cbsumastre/agent-skills` or, in Claude Code, `/plugin marketplace add cbsumastre/agent-skills`. MIT licensed.

---

## 📚 Índice

- [🤔 ¿Qué es esto?](#-qué-es-esto)
- [🗂️ Skills disponibles](#️-skills-disponibles)
- [🏗️ `configurar-entorno-desarrollo` en detalle](#️-configurar-entorno-desarrollo-en-detalle)
- [🚀 Instalar](#-instalar)
- [🔄 Mantener al día](#-mantener-al-día)
- [📦 Publicar una versión](#-publicar-una-versión)
- [🧑‍💻 Desarrollar](#-desarrollar)
- [🔗 Usar los skills del repo sin instalador](#-usar-los-skills-del-repo-sin-instalador)
- [➕ Añadir un skill nuevo](#-añadir-un-skill-nuevo)
- [🧪 Probar un skill](#-probar-un-skill)
- [📁 Estructura del repo](#-estructura-del-repo)
- [📝 Convenciones](#-convenciones)
- [🤝 Contribuir](#-contribuir)

---

## 🤔 ¿Qué es esto?

Un **skill** es una carpeta con instrucciones (y, si hace falta, plantillas y scripts) que un agente de código lee cuando la tarea lo pide. Es como enseñarle a un compañero nuevo *"así es como lo hacemos aquí"* una sola vez, en lugar de repetírselo en cada proyecto. 🎓

Este repositorio es **mi colección personal de skills**. La idea es que crezca con el tiempo: cada vez que descubra que repito algo a mis agentes, lo convierto en un skill y lo tengo disponible en cualquier sitio donde trabaje (mi portátil, un contenedor, otro equipo…).

### 🌍 Funciona en muchos agentes

Los skills siguen el estándar abierto [Agent Skills](https://agentskills.io), así que no dependen de un único agente:

| Agente | ¿Compatible? |
| --- | :---: |
| 🟠 Claude Code | ✅ |
| 🟢 opencode | ✅ |
| 🔵 Codex | ✅ |
| 🟣 Antigravity CLI | ✅ |
| ⚫ GitHub Copilot | ✅ |
| 🧩 Cualquier otro agente compatible con el estándar | ✅ |

Por eso las instrucciones están escritas en **lenguaje neutro**: dicen "pregunta al usuario", no "usa la herramienta X de tal agente". Cada agente usa lo que tenga a mano. 🤝

---

## 🗂️ Skills disponibles

| Skill | Qué hace |
| --- | --- |
| 🏗️ [`configurar-entorno-desarrollo`](skills/configurar-entorno-desarrollo/SKILL.md) | Crea y mantiene el entorno de un proyecto: devcontainer con compose, `AGENTS.md`, los agentes que elijas, sus MCPs, skills extra, servicios y carpeta `tmp/`. En proyectos ya iniciados añade lo que falte y propone las convenciones nuevas. Antes de publicar en GitHub, asesora para proteger `main`, guardar los secrets y activar los avisos de seguridad. |
| 🗺️ [`planificar-proyecto`](skills/planificar-proyecto/SKILL.md) | Decide contigo cómo abordar una app o funcionalidad y lo deja en `plan/`: mapa de historias, esqueleto andante, rebanadas verticales en orden, decisiones técnicas como ADRs y, para la siguiente rebanada, un pitch con apetito, riesgos y tareas. También replanifica con lo aprendido. |
| 🔨 [`implementar-plan`](skills/implementar-plan/SKILL.md) | Implementa la rebanada en curso de `plan/` tarea a tarea: programa, verifica, marca la tarea y se para para que revises y hagas el commit (te propone el mensaje). Para si algo contradice el plan, en lugar de improvisar. |

### 🔄 Planificar y construir: el ciclo

`planificar-proyecto` e `implementar-plan` trabajan por turnos y se pasan el relevo con archivos, no con la conversación, así que puedes usar agentes o sesiones distintas para cada uno:

1. 🗺️ **Planificas**: se decide el mapa y la siguiente rebanada, con sus decisiones (ADRs), su apetito y sus tareas, en `plan/`.
2. 🔨 **Implementas**: tarea a tarea, con una parada y un commit tuyo tras cada una. Lo aprendido queda en el registro de la rebanada.
3. 🔁 **Replanificas**: con lo aprendido se ajusta el mapa y se da forma a la siguiente rebanada.

Mezcla **Story Mapping** y esqueleto andante (el *qué* y el orden), **ADRs** (el *cómo*, decidido justo antes de necesitarlo) y el **apetito** de Shape Up (un límite de tiempo por rebanada). No es SDD: no se especifica todo al principio.

> 🌱 **Próximamente:** esta tabla irá creciendo. ¿Tienes una idea? Mira [cómo añadir un skill nuevo](#-añadir-un-skill-nuevo).

---

## 🏗️ `configurar-entorno-desarrollo` en detalle

> 🔁 **Antes se llamaba `entorno-proyecto` (y antes `nuevo-proyecto`).** Si lo tenías instalado con alguno de esos nombres, desinstálalo (`npx skills remove entorno-proyecto -g` o `claude plugin uninstall entorno-proyecto@cbsumastre`; para `nuevo-proyecto`, `npx skills remove nuevo-proyecto -g` o `claude plugin uninstall nuevo-proyecto@cbsumastre-skills`) e instala `configurar-entorno-desarrollo`. Los proyectos creados con la versión anterior se migran desde el modo ajuste (*"revisa el entorno"*): conserva los logins de los agentes y los datos de Postgres y Redis.

Es el primer skill del repo y el que reproduce **mi forma de montar siempre un proyecto**. Sirve durante toda la vida del proyecto, no solo el primer día. Se activa solo cuando digo cosas como *"empezamos proyecto"*, *"monta el entorno"*, *"añade Redis al devcontainer"*, *"mete Codex"*, *"revisa el entorno"* o *"prepara el repo para GitHub"*. Su `description` dice también cuándo **no** usarlo (programar la app, CI, despliegues, commits…), para que no salte con cualquier mención a Docker o a GitHub. 🗣️

### 🎭 Tres modos

| Modo | Cuándo | Qué hace |
| --- | --- | --- |
| 🆕 **Nuevo** | La carpeta aún no tiene entorno | Pregunta todo lo necesario **en un solo mensaje**, genera los archivos y deja el proyecto listo para *"Reopen in Container"*. |
| 🔧 **Ajuste** | Ya existe `.devcontainer/` | Añade o cambia lo que no se previó (un agente, un servicio, un MCP, un stack, extensiones, versiones…) **sin pisar** los cambios que hice a mano. |
| 🐙 **GitHub** | Voy a crear el repo en GitHub o hacerlo público | Revisa que no haya secretos en el historial y propone, en un solo mensaje, proteger `main` con un *ruleset*, guardar los secrets con `gh secret set`, activar Dependabot, secret scanning y el aviso privado de vulnerabilidades, y los archivos de comunidad. Comprueba qué permite mi plan de GitHub, enseña cada comando y **nunca hace push**. |

> 🐙 Como el momento de publicar llega cuando el skill ya no está activo, el `AGENTS.md` generado incluye una sección *"Publicar en GitHub"*: cualquier agente del proyecto ofrece esa revisión cuando ve que voy a publicar.

> 💡 El código de la aplicación (`create-vite`, Spring Initializr, `uv init`…) se genera **después, ya dentro del contenedor**, porque el anfitrión puede no tener Node, Java ni Python instalados.

### 🧭 Paso a paso

0. 🔔 **¿Hay versión nueva del skill?** Si el skill es un clon de git, comprueba (sin bloquear nunca) si va por detrás del remoto y ofrece actualizar.
1. 🕵️ **Detectar el modo:** nuevo o ajuste, según haya o no `.devcontainer/`. Si ya hay código, lo respeta y deduce el stack de él; si ya hay un `AGENTS.md`, lo fusiona en vez de pisarlo.
2. ❓ **Preguntar lo que falte, de una vez**, en dos bloques: el **proyecto** (nombre, descripción, stack, agentes, servicios, MCPs, skills extra, extensiones, Docker dentro del contenedor) y las **preferencias** (zona horaria, idioma del código, modelo de Claude, extensión de uso, PWA, Tidy Tint, nombre del compose e identidad de git con su alcance), estas con todo rellenado por defecto para contestar "ok".
3. 📖 **Leer referencias y consultar versiones:** ejecuta `scripts/versiones.sh` para obtener la última versión estable de cada herramienta. **Nunca se escriben versiones de memoria.** 🚫🧠
4. 📝 **Generar los archivos** (ver abajo).
5. 🌿 **Git:** hace `git init -b main` si hace falta y configura la identidad. **Nunca hace commits**: eso lo hago yo. ✋
6. ✅ **Comprobar:** valida sintaxis de scripts, JSON, TOML, compose y `devcontainer.json`, y que no queden marcadores `{{…}}` sin rellenar.
7. 📋 **Resumen final:** archivos creados, versiones usadas, decisiones que tomó por su cuenta y siguientes pasos.
8. 🧠 **Aprender:** si corregí algo durante la ejecución, propone incorporarlo al propio skill para la próxima vez. El skill mejora con el uso. 📈

### 📦 Lo que genera

```text
.devcontainer/
├── docker-compose.yaml   # contenedor de desarrollo + servicios (Postgres, Redis…)
├── Dockerfile            # imagen del contenedor
├── devcontainer.json     # base común + bloques del stack
└── post-create.sh        # instalación de agentes, skills y herramientas
.claude/settings.json     # configuración de Claude Code
AGENTS.md                 # instrucciones para TODOS los agentes
CLAUDE.md                 # importa AGENTS.md y añade lo específico de Claude Code
.mcp.json                 # MCPs de Claude Code y Copilot (si los hay)
opencode.json             # MCPs de opencode
.codex/config.toml        # MCPs de Codex (si se eligió)
.agents/mcp_config.json   # MCPs de Antigravity (si se eligió)
.gitignore
.vscode/settings.json     # color de Tidy Tint (si se instala)
tmp/                      # carpeta de temporales de los agentes
```

### 🧱 Stacks soportados

| Tipo | Opciones |
| --- | --- |
| 🎨 Frontend | Vue o React con Vite · Nuxt · Next.js · Astro · Angular · Expo (React Native) |
| ⚙️ Backend | Node · Spring Boot (con o sin Vaadin) · Quarkus · Python con FastAPI · Go |
| 🖥️ Escritorio | Tauri |
| 🧠 IA | LangChain4j (junto a Spring Boot o Quarkus) · IA en Python o Node · Ollama en el anfitrión |

Se pueden **combinar** (por ejemplo, Vue + Spring Boot). Y si el stack no tiene referencia, el skill adapta la base común con el mismo criterio, comprobando todo en la documentación oficial. 📚

### 🤖 Agentes, MCPs y servicios

- **Agentes en el contenedor:** 🟠 Claude Code y 🟢 opencode por defecto; opcionalmente 🔵 Codex, 🟣 Antigravity CLI o ⚫ GitHub Copilot CLI.
- **MCPs:** ninguno, 🎭 Playwright o 🅥 Vaadin (se propone por defecto si el stack incluye Vaadin). Cada agente recibe su propio archivo de configuración.
- **Servicios:** 🐘 Postgres, 🔴 Redis u otros, en el mismo compose que el contenedor: arrancan con él y se ven por su nombre (`postgres:5432`).
- **Sin red del anfitrión ni socket de Docker:** funciona igual en Linux y en macOS, y ningún agente tiene acceso al Docker de la máquina (salvo que lo pidas para Testcontainers o Dev Services, con aviso). 🔒
- **Ollama:** 🦙 si el proyecto usa IA local (Java, Python o Node), se conecta al Ollama del anfitrión en `host.docker.internal` y se pregunta qué modelos necesita.

### 🎁 Detalles que se agradecen

- 🎨 **Tidy Tint:** extensión de VS Code que tiñe la barra de título, la de actividad y la de estado con un color distinto por proyecto, para distinguir las ventanas de un vistazo. El color lo calcula `scripts/color-tidy-tint.sh`.
- 🗑️ **`tmp/`:** carpeta dentro del proyecto donde los agentes dejan scripts y salidas temporales. Git ignora su contenido.
- 🧩 **Skills extra:** recomienda skills (diseño, frontend, testing, base de datos…) según el stack, deja instalar los que ya conozca y ofrece buscar otros en vivo.
- 💬 **Comentarios que explican el porqué:** todas las plantillas llevan comentarios en español para cuando vuelva al proyecto meses después.

### 🗺️ Mapa de archivos del skill

```text
skills/configurar-entorno-desarrollo/
├── SKILL.md                      # el "cerebro": pasos y reglas (≈180 líneas)
├── references/                   # documentación que se carga solo cuando hace falta
│   ├── devcontainer.md           #   base común y cómo combinar plantillas
│   ├── agentes.md                #   AGENTS.md, CLAUDE.md y MCPs
│   ├── agentes-cli.md            #   Codex, Antigravity y Copilot
│   ├── servicios.md              #   Postgres, Redis…
│   ├── ollama.md                 #   Ollama en el anfitrión
│   ├── skills-recomendadas.md    #   skills extra según el stack
│   ├── ajustar.md                #   modo ajuste (proyectos ya iniciados)
│   ├── github.md                 #   modo GitHub (preparar el repo para publicarlo)
│   ├── aprender.md               #   cómo proponer mejoras al propio skill
│   └── stacks/                   #   una guía por stack (angular, go, nuxt…)
├── scripts/                      # bash portable (también en macOS)
│   ├── versiones.sh              #   últimas versiones estables
│   └── color-tidy-tint.sh        #   colores de Tidy Tint
└── assets/                       # plantillas que se copian o adaptan
    ├── docker-compose.yaml
    ├── servicios/                #   fragmentos de Postgres y Redis
    ├── Dockerfile
    ├── devcontainer.base.jsonc
    └── post-create.sh
```

> 🪄 **Divulgación progresiva:** `SKILL.md` se mantiene corto y solo lee cada archivo de `references/` cuando le toca. Así el agente no se satura con información que no necesita.

---

## 🚀 Instalar

Con el instalador [`skills`](https://github.com/vercel-labs/skills) (requiere Node 22.20 o superior), para todos tus proyectos (`-g`) y en los agentes que uses (`-a`):

```bash
npx skills add cbsumastre/agent-skills --skill configurar-entorno-desarrollo -g -a claude-code opencode codex antigravity-cli github-copilot
```

Para planificar y construir, instala las dos juntas (cada una funciona sola, pero `implementar-plan` necesita el `plan/` que crea `planificar-proyecto`):

```bash
npx skills add cbsumastre/agent-skills --skill planificar-proyecto --skill implementar-plan -g -a claude-code opencode codex antigravity-cli github-copilot
```

🔗 Por defecto crea *symlinks* a una copia canónica, así que actualizar es un solo comando.

### 🟠 Como plugin de Claude Code

El repo es también un *marketplace* de plugins de Claude Code llamado `cbsumastre`, con un plugin por skill:

```bash
claude plugin marketplace add cbsumastre/agent-skills
claude plugin install configurar-entorno-desarrollo@cbsumastre
claude plugin install planificar-proyecto@cbsumastre
claude plugin install implementar-plan@cbsumastre
```

Instalado así, el comando lleva el nombre del plugin como prefijo: `/configurar-entorno-desarrollo:configurar-entorno-desarrollo`.

### 📦 A mano

Cada versión tiene una [release](../../releases) con un zip del skill: descomprímelo en la carpeta de skills de tu agente o súbelo a claude.ai como skill personalizado.

> 🔒 Mientras el repo sea privado, todas estas formas necesitan acceso al repo (por ejemplo, `gh auth login`), y skills.sh no lo indexa.

---

## 🔄 Mantener al día

```bash
npx skills check        # ¿hay versión nueva? 🔍
npx skills update -g    # actualiza los skills globales ⬆️
claude plugin marketplace update cbsumastre # si lo instalaste como plugin
```

Si lo tienes enlazado desde un clon del repo (symlinks), el propio `configurar-entorno-desarrollo` comprueba al empezar si el clon va por detrás y avisa. 🔔

---

## 📦 Publicar una versión

Cada skill tiene su propia versión en el *frontmatter* (`metadata.version`) y se publica por separado:

1. ✏️ Cambia el skill y sube su `metadata.version` (por ejemplo, de `"2.0"` a `"2.1"`).
2. ⬆️ Haz *push* a `main`.
3. 🤖 El workflow [`publicar.yml`](.github/workflows/publicar.yml) valida todos los skills y, por cada versión que aún no tenga etiqueta, crea la etiqueta `<skill>/v<versión>` y una *release* con el zip del skill y los commits que lo tocaron.

Si cambias un skill sin subir su versión, el workflow avisa y no publica nada.

`npx skills` y el marketplace de Claude Code leen el repo directamente, así que no necesitan ningún paso más. skills.sh muestra los skills cuando la gente empieza a instalarlos, agrupados según [`skills.sh.json`](skills.sh.json).

### 🛡️ Al hacer público el repo

```bash
gh repo edit --visibility public --accept-visibility-change-consequences
bash scripts/proteger-main.sh
```

[`proteger-main.sh`](scripts/proteger-main.sh) activa el aviso privado de vulnerabilidades (el canal que indica [`SECURITY.md`](SECURITY.md)) y crea un *ruleset* en `main`: nadie puede borrarla ni reescribir su historial, y todo cambio entra por *pull request* con mi aprobación (soy el *code owner* de todo, según [`CODEOWNERS`](.github/CODEOWNERS)) y con la validación en verde. Yo, como administrador, puedo seguir haciendo *push* directo. Con el repo privado no hace nada, porque en el plan gratuito de GitHub los *rulesets* solo funcionan en repos públicos.

---

## 🧑‍💻 Desarrollar

1. Abre el repo en VS Code.
2. Ejecuta **"Dev Containers: Reopen in Container"**. 📦
3. Dentro, la carpeta `skills/` está montada como:
   - `~/.claude/skills` → skills personales de Claude Code 🟠
   - `~/.agents/skills` → ruta común que leen opencode 🟢 y Codex 🔵

⚡ Los cambios se ven **al momento**, sin reinstalar nada.

> ⚠️ `skills/synced/` **no es de este repo**: son las skills de la cuenta de claude.ai que Claude Code sincroniza en esa misma carpeta. Está en `.gitignore`; no la edites ni la publiques.

---

## 🔗 Usar los skills del repo sin instalador

Para trabajar con el clon del repo en lugar de una copia instalada, enlaza cada skill en las carpetas de tus agentes:

```bash
REPO=~/code/agent-skills
for dir in ~/.claude/skills ~/.agents/skills; do   # Claude Code; opencode y Codex
  mkdir -p "$dir"
  for s in "$REPO"/skills/*/; do
    name=$(basename "$s")
    # skills/synced/ son las skills de claude.ai que Claude Code sincroniza al montar skills/ en el
    # contenedor: no son de este repo (están en .gitignore) y no se enlazan.
    [ "$name" = synced ] && continue
    ln -sfn "$s" "$dir/$name"
  done
done
```

- 🟣 Antigravity CLI lee `~/.gemini/skills` y ⚫ GitHub Copilot `~/.copilot/skills`: añade esas carpetas al bucle si los usas.
- 🔁 Hay que repetirlo solo al añadir un skill nuevo. Los cambios en los existentes se ven al momento, y `git pull` los actualiza.
- 🧠 Con los symlinks, el paso de "aprender" de `configurar-entorno-desarrollo` puede proponer cambios directamente en el clon del repo.

---

## ➕ Añadir un skill nuevo

1. 📂 Crea `skills/<nombre-del-skill>/` (el nombre en minúsculas y con guiones, máximo 64 caracteres, sin guiones dobles).
2. 📝 Escribe `SKILL.md` con su *frontmatter*:

   ```markdown
   ---
   name: nombre-del-skill
   description: Qué hace y en qué situaciones usarlo, incluidas formas de pedirlo que no lo nombren.
   license: MIT
   metadata:
     author: cbsumastre
     version: "1.0"
   ---

   # Instrucciones del skill…
   ```

3. 📚 Si crece, mueve el detalle a `references/` e indica en `SKILL.md` cuándo leer cada archivo.
4. 🧪 [Pruébalo](#-probar-un-skill) con al menos dos agentes distintos.
5. 🟠 Añade su entrada al marketplace en [`.claude-plugin/marketplace.json`](.claude-plugin/marketplace.json) (copia la de `configurar-entorno-desarrollo` y cambia el nombre, la ruta y la descripción).
6. 🏷️ Ponlo en un grupo de [`skills.sh.json`](skills.sh.json) (opcional: sin grupo, sale al final de la página del repo en skills.sh).
7. 🗂️ Añádelo a la tabla de [skills disponibles](#️-skills-disponibles) y al desplegable de la plantilla de errores ([`error.yml`](.github/ISSUE_TEMPLATE/error.yml)).
8. ✅ Ejecuta `bash scripts/validar-skills.sh`: comprueba todo lo anterior.

> 🎯 La `description` es lo que decide **cuándo se activa** el skill, así que merece cuidado: dilo todo ahí.

---

## 🧪 Probar un skill

1. 📁 Crea una carpeta en `pruebas/`, por ejemplo `pruebas/vue-postgres/`, y abre un terminal en ella.
2. ▶️ Ejecuta un agente (`claude`, `opencode`…) y lanza el skill (por ejemplo `/configurar-entorno-desarrollo`) con un caso realista. Conviene probar al menos con **dos agentes distintos**.
3. 🔍 Revisa los archivos generados y compruébalos con `bash scripts/probar-devcontainer.sh pruebas/<carpeta>`: valida JSON, TOML, compose y `devcontainer.json`, y construye la imagen (`--sin-build` para solo lo rápido). Corrige el skill en `skills/`.
4. 🧹 Borra la carpeta de prueba al terminar.

> 🐳 Para comprobar un devcontainer generado de verdad (reabrirlo en contenedor), hay que probar **desde el anfitrión** en una carpeta fuera de este repo.

### ✅ Comprobaciones rápidas

```bash
bash scripts/validar-skills.sh

# Plantillas de configurar-entorno-desarrollo: lo mismo que el job "devcontainer" del workflow
bash scripts/rellenar-plantillas.sh servicios pruebas/ci-servicios   # base | servicios | java
bash scripts/probar-devcontainer.sh pruebas/ci-servicios
```

Comprueba en cada skill el *frontmatter* (`name` igual a la carpeta, `description` de 1024 caracteres como máximo, `license` y `metadata.version`), la sintaxis de sus scripts de shell y que esté dado de alta en el marketplace. Es lo mismo que ejecuta el workflow en cada *push* y *pull request*.

> 🔒 Si el repo no es público (o no tiene remoto en GitHub), el script termina sin validar nada, y el workflow tampoco publica *releases*. Para validar igualmente: `bash scripts/validar-skills.sh --forzar`.

---

## 📁 Estructura del repo

```text
agent-skills/
├── skills/                 # 🧰 los skills (uno por carpeta)
│   └── <nombre-del-skill>/
│       ├── SKILL.md        #   obligatorio: frontmatter + instrucciones
│       ├── references/     #   documentación que se carga bajo demanda
│       ├── scripts/        #   scripts que el skill ejecuta
│       └── assets/         #   plantillas que el skill copia o adapta
├── pruebas/                # 🧪 carpetas de prueba desechables (no se versiona)
├── scripts/                # ✅ herramientas del repo (validar-skills.sh, proteger-main.sh)
├── docs/                   # 🎨 recursos del README (logo)
├── .claude-plugin/         # 🟠 marketplace.json: el repo como marketplace de Claude Code
├── .github/                # 🤖 workflows/publicar.yml (valida y publica releases por skill), CODEOWNERS
│                           #    y plantillas de issues y pull requests
├── .devcontainer/          # 📦 entorno de desarrollo del propio repo
├── skills.sh.json          # 🏷️ grupos de skills en la página de skills.sh
├── LICENSE                 # ⚖️ MIT
├── CONTRIBUTING.md         # 🤝 qué se puede hacer con el repo y cómo contribuir
├── CODE_OF_CONDUCT.md      # 🫶 código de conducta (Contributor Covenant 2.1)
├── SECURITY.md             # 🔒 cómo reportar vulnerabilidades
├── AGENTS.md               # 📖 instrucciones para los agentes
└── CLAUDE.md               # 🟠 importa AGENTS.md + lo específico de Claude Code
```

---

## 📝 Convenciones

- 🇪🇸 **Todo en español:** instrucciones, plantillas y comentarios.
- 📏 **Cumplir la especificación** de Agent Skills (`name`, `description`; opcionales: `license`, `compatibility`, `metadata`). En este repo, `license: MIT` y `metadata.version` son obligatorios.
- 🏷️ **Una versión por skill:** se sube `metadata.version` al cambiar el skill, y el workflow publica la *release*.
- 🤝 **Neutros respecto al agente:** nada de herramientas propias de un solo agente.
- 🐚 **Scripts portables:** solo bash, curl, grep, sed… (el anfitrión puede ser macOS con bash 3.2, sin `jq` ni Python).
- ✂️ **`SKILL.md` corto** (idealmente < 500 líneas); el detalle, en `references/`.
- 💭 **Explicar el porqué** de cada regla: el modelo generaliza mejor cuando entiende el motivo.
- 🔎 **Nada de versiones de memoria:** se comprueban en la documentación oficial.
- ✍️ **Commits** en [Conventional Commits](https://www.conventionalcommits.org/es/) en español, hechos siempre por mí: `feat(configurar-entorno-desarrollo): añade stack de Angular`.

---

## 🤝 Contribuir

¡Las ideas, los avisos de errores y los *pull requests* son bienvenidos! 💌

- 📖 Lee [`CONTRIBUTING.md`](CONTRIBUTING.md): qué puedes hacer con los skills (usarlos, modificarlos y forkearlos según la [licencia MIT](LICENSE)) y cómo preparar un aporte. Para un skill nuevo o un cambio grande, abre antes un *issue*.
- 🫶 Al participar aceptas el [código de conducta](CODE_OF_CONDUCT.md).
- 🔒 Las vulnerabilidades se reportan en privado, nunca en un *issue*: mira [`SECURITY.md`](SECURITY.md).
