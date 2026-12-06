# agent-skills

Repositorio con mis skills para agentes de código (Claude Code, opencode, Codex, Antigravity CLI, GitHub Copilot…), según el estándar abierto Agent Skills (agentskills.io). Cada skill es una carpeta dentro de `skills/`.

## Entorno

- Se trabaja dentro de un devcontainer (`.devcontainer/`) con usuario `vscode` y el proyecto en `/workspace`.
- La carpeta `skills/` está montada en `/home/vscode/.claude/skills` (Claude Code) y en `/home/vscode/.agents/skills` (ruta común que leen opencode y Codex): dentro del contenedor, los agentes usan directamente los skills de este repo, y los cambios tienen efecto sin reinstalar nada.
- En el anfitrión, los skills se instalan con `npx skills add` o se enlazan con symlinks desde las carpetas de cada agente (ver README.md).
- `skills/synced/` no es de este repo: son las skills de la cuenta de claude.ai que Claude Code sincroniza en `~/.claude/skills/synced/`, que dentro del contenedor es esta carpeta. Está en `.gitignore`; no la edites ni la publiques.

## Estructura

```text
skills/
└── <nombre-del-skill>/
    ├── SKILL.md        # obligatorio: frontmatter (name, description) + instrucciones
    ├── references/     # documentación que el skill carga solo cuando la necesita
    ├── scripts/        # scripts que el skill ejecuta (bash portable: también en macOS)
    └── assets/         # plantillas y archivos que el skill copia o adapta
pruebas/                # carpetas de prueba desechables (no se versiona)
scripts/validar-skills.sh       # valida todos los skills (lo usa también el workflow)
scripts/rellenar-plantillas.sh  # rellena las plantillas de configurar-entorno-desarrollo para una combinación fija (CI)
scripts/probar-devcontainer.sh  # valida y construye el devcontainer de un proyecto generado
.claude-plugin/marketplace.json # el repo como marketplace de Claude Code (cbsumastre), un plugin por skill
skills.sh.json                  # grupos de skills en la página del repo en skills.sh
.github/workflows/publicar.yml  # valida y crea una release por cada versión nueva de un skill
.github/ISSUE_TEMPLATE/         # plantillas de issues (la de errores lista los skills) y pull_request_template.md
CONTRIBUTING.md, CODE_OF_CONDUCT.md, SECURITY.md  # normas para quien use o contribuya al repo público
```

## Publicación

- Cada skill se versiona por separado con `metadata.version` en su `SKILL.md`. Al cambiar un skill, propón subir la versión: el workflow solo publica (etiqueta `<skill>/v<versión>` y release con el zip) cuando llega a `main` una versión sin etiqueta.
- Al crear un skill nuevo: añade su entrada en `.claude-plugin/marketplace.json` (sin ella no se instala como plugin), ponlo en un grupo de `skills.sh.json`, en la tabla de skills del README y en el desplegable de `.github/ISSUE_TEMPLATE/error.yml`.
- Al hacer público el repo, `bash scripts/proteger-main.sh` activa el aviso privado de vulnerabilidades (el canal de `SECURITY.md`) y protege `main` con un ruleset: cambios solo por pull request aprobado por el usuario (code owner en `.github/CODEOWNERS`) y con los jobs `validar` y `devcontainer` (uno por combinación de la matriz) en verde. Si renombras esos jobs o cambias la matriz, actualiza el script.
- El nombre del marketplace es `cbsumastre`: `agent-skills` está reservado por Anthropic y Claude Code lo rechazaría.

## Convenciones para escribir skills

- Todo en español: instrucciones, plantillas y comentarios.
- Cumplir la especificación de Agent Skills: `name` en minúsculas con guiones (máximo 64 caracteres, sin guiones dobles), igual que el nombre de la carpeta; `description` de 1024 caracteres como máximo. Campos opcionales permitidos: `license`, `compatibility`, `metadata`. En este repo son obligatorios `license: MIT` y `metadata.version`.
- Instrucciones neutras respecto al agente: nada de herramientas propias de uno solo ("usa AskUserQuestion"). Se escribe "pregunta al usuario", y cada agente usa lo que tenga. Las rutas, relativas a la carpeta del skill.
- La `description` es lo que decide cuándo se activa el skill: debe decir qué hace y en qué situaciones usarlo, incluidas formas de pedirlo que no lo nombren.
- `planificar-proyecto` e `implementar-plan` comparten el formato de la carpeta `plan/` de los proyectos, y cada skill se instala por separado: el formato lo definen las plantillas y `scripts/comprobar-plan.sh` de `planificar-proyecto`, y `implementar-plan/references/formato-plan.md` es su resumen. Si cambias uno, cambia el otro.
- Los scripts de `scripts/` se ejecutan en el anfitrión, que puede ser macOS (bash 3.2, sin jq ni Python garantizados): usar solo bash, curl, grep, sed y similares.
- `SKILL.md` corto (idealmente menos de 500 líneas): el detalle va en `references/` y se indica en `SKILL.md` cuándo leer cada archivo.
- Explicar el porqué de las reglas en lugar de órdenes en mayúsculas: el modelo generaliza mejor cuando entiende el motivo.
- Las plantillas de `assets/` llevan comentarios que explican las decisiones no obvias.
- No escribir de memoria versiones ni configuraciones de herramientas externas (MCPs, imágenes, librerías): comprobarlas en su documentación oficial.

## Probar un skill

1. Crear una carpeta en `pruebas/`, por ejemplo `pruebas/vue-postgres/`, y abrir un terminal en ella.
2. Ejecutar un agente (`claude`, `opencode`…) y lanzar el skill (por ejemplo `/configurar-entorno-desarrollo`) con un caso realista. Conviene probar al menos con dos agentes distintos.
3. Revisar los archivos generados y comprobarlos con `bash scripts/probar-devcontainer.sh pruebas/<carpeta>`: valida JSON, TOML, compose y `devcontainer.json`, y construye la imagen (`--sin-build` para solo lo rápido). Corregir el skill en `skills/`.
4. Borrar la carpeta de prueba al terminar.

Para comprobar un devcontainer generado de verdad (reabrirlo en contenedor), hay que probar desde el anfitrión en una carpeta fuera de este repo.

## Comprobaciones

- `bash scripts/validar-skills.sh`: frontmatter de cada SKILL.md (`name` igual a la carpeta, `description` ≤ 1024 caracteres, `license`, `metadata.version`), `bash -n` de sus scripts y alta en el marketplace. Ejecútalo tras cambiar cualquier skill. Si el repo no es público termina sin validar; para comprobar los cambios de todos modos, usa `--forzar`.
- Si cambias `.claude-plugin/marketplace.json`: `claude plugin validate .`.
- Si cambias las plantillas de `skills/configurar-entorno-desarrollo/assets/`: `bash scripts/rellenar-plantillas.sh <base|servicios|java> pruebas/ci-<combinación>` y `bash scripts/probar-devcontainer.sh pruebas/ci-<combinación>` (lo mismo que hace el job `devcontainer`). Si cambias un bloque de stack que el script copia (el de Java), actualízalo también allí.

## Commits

Los commits los hace siempre el usuario. No ejecutes nunca `git commit` ni `git push`.

Formato: Conventional Commits en español. `tipo(ámbito opcional): descripción`, con la descripción en minúscula, en imperativo ("añade", "corrige") y sin punto final. El ámbito suele ser el nombre del skill: `feat(configurar-entorno-desarrollo): añade stack de Angular`. Tipos: feat, fix, refactor, docs, test, chore. Cuerpo opcional, separado por una línea en blanco, para explicar el porqué.

Ningún mensaje lleva atribución: nada de `Co-Authored-By`, "Generated with…" ni menciones a asistentes de IA.

Cuando el usuario pida mensajes de commit para los cambios staged:

1. Revisa `git diff --staged --stat` y `git diff --staged`.
2. Agrupa los archivos por feature o propósito. Cada archivo va en un solo grupo.
3. Para cada grupo, muestra sus archivos y 3 opciones de mensaje distintas.
4. Espera a que el usuario elija.
5. Genera un único bloque de comandos, sin ejecutarlo, que empiece por `git reset` y luego, por cada grupo, `git add -- <archivos>` y `git commit -m "<mensaje>"`.

Avisos si aplican: en un repositorio sin commits, `git reset` puede fallar (usar `git rm -r --cached -q .`); si un archivo estaba staged solo en parte, `git reset` + `git add` lo añadiría entero.
