# AGENTS.md, CLAUDE.md, .claude/settings.json y los MCPs de cada agente

**AGENTS.md** lleva lo que sirve a cualquier agente (lo leen opencode, Codex, Antigravity CLI y Copilot CLI). **CLAUDE.md** lo importa y añade lo específico de Claude Code. La configuración (modelo, atribución, permisos, MCPs) va en archivos de configuración: un texto en CLAUDE.md no cambia el modelo ni los permisos. Todo en español.

## AGENTS.md

Rellena lo que se sepa, marca con `TODO:` lo que dependa de código que aún no existe (la estructura de carpetas exacta, por ejemplo) y elimina las secciones que no apliquen.

```markdown
# {{NOMBRE}}

{{Descripción en una o dos frases.}}

## Stack

- {{Lenguajes, frameworks y versiones, con las versiones reales del proyecto (de versiones.sh y de los manifiestos): Java (Temurin), Spring Boot, Vaadin… / Node, Vue…}}

## Entorno

- Se trabaja dentro de un devcontainer (`.devcontainer/`) con usuario `vscode` y el proyecto en `/workspace`.
- El contenedor y los servicios se definen en `.devcontainer/docker-compose.yaml` y arrancan juntos al abrir el proyecto. Los puertos de la app los reenvía VS Code al anfitrión (`http://localhost:<puerto>` en su navegador). Lo que corre en el anfitrión se alcanza en `host.docker.internal`.
- Dentro del contenedor no hay Docker. {{Si se eligió Docker dentro del contenedor, en su lugar: "El contenedor tiene acceso al Docker del anfitrión, que equivale a ser root en la máquina: no ejecutes contenedores ni imágenes que el usuario no haya pedido."}}
- GitHub CLI (`gh`) está instalado; la sesión se inicia una vez con `gh auth login`.
- {{Servicios: references/servicios.md, sección AGENTS.md.}}
- {{Ollama: references/ollama.md, sección AGENTS.md.}}

## Comandos

| Acción | Comando |
| --- | --- |
| {{Arrancar en desarrollo}} | `{{…}}` |
| {{Tests}} | `{{…}}` |
| {{Build}} | `{{…}}` |
| {{Lint / formato}} | `{{…}}` |

## Estructura

{{Carpetas principales y qué va en cada una. TODO si aún no hay código.}}

## Convenciones

- {{Convenciones del stack, de la referencia correspondiente.}}
- Código, nombres y comentarios: {{idioma elegido en el paso 2 de SKILL.md; por defecto, identificadores en inglés y comentarios en español}}.

## PWA

{{Solo para aplicaciones web y si el usuario quiere PWA (preferencias): el bloque de la referencia del stack. Si no, elimina la sección.}}

## Archivos temporales

- Los scripts de un solo uso, las salidas de comandos y las pruebas sueltas van en `tmp/`, en la raíz del proyecto. No van en `/tmp` del sistema ni sueltos en la raíz ni en las carpetas del código.
- Su contenido no se versiona y se puede vaciar en cualquier momento: no dejes ahí nada que haga falta conservar. Si algo resulta útil, muévelo a su sitio (por ejemplo, `scripts/`).
- Si una herramienta del proyecto recoge `tmp/` (tsconfig, ESLint, tests, Maven…), exclúyela en su configuración.

## Publicar en GitHub

Cuando el usuario vaya a crear el repositorio en GitHub, hacerlo público o preparar CI o despliegues, ofrécele una vez revisar antes:

- que no haya secretos en el código ni en el historial (`.env` en `.gitignore`);
- proteger `main` con un ruleset (sin borrado ni force push, cambios por pull request, CI obligatoria), con bypass para el administrador si trabaja solo;
- guardar los secrets de los workflows con `gh secret set NOMBRE` (el valor lo pega él en el prompt, nunca en el chat) y dar a los workflows `permissions` mínimos;
- activar los avisos de Dependabot, secret scanning y el aviso privado de vulnerabilidades, según lo que permita su plan de GitHub (compruébalo en la documentación de GitHub);
- si va a ser público: `LICENSE`, `SECURITY.md`, `CONTRIBUTING.md` y `CODE_OF_CONDUCT.md`.

Si acepta y tiene el skill `configurar-entorno-desarrollo`, úsalo ("prepara el repo para GitHub"): tiene la guía completa. Nada se configura en GitHub sin su confirmación, enseñando antes cada comando, y el push lo hace él.

## Commits

Los hace siempre el usuario: nunca ejecutes `git commit` ni `git push`.

Conventional Commits en español: `tipo(ámbito opcional): descripción`, en minúscula, imperativo ("añade", "corrige") y sin punto final. Tipos: feat, fix, refactor, docs, test, chore, build, ci, perf, style. Cuerpo opcional, tras una línea en blanco, con el porqué. Sin atribución: ni `Co-Authored-By`, ni "Generated with…", ni menciones a asistentes de IA.

Si pide mensajes para los cambios staged:

1. Revisa `git diff --staged --stat` y `git diff --staged`.
2. Agrupa los archivos por feature o propósito, cada uno en un solo grupo.
3. Por grupo, muestra sus archivos y 3 mensajes distintos, no tres redacciones de lo mismo (varía tipo, ámbito o enfoque cuando tenga sentido).
4. Espera a que elija.
5. Da un único bloque de comandos, sin ejecutarlo: `git reset` y, por grupo, `git add -- <archivos>` y `git commit -m "<mensaje>"` (un `-m` más por párrafo del cuerpo).

Avisa si aplica: sin commits previos, `git reset` puede fallar (usa `git rm -r --cached -q .`); un archivo staged en parte (`git add -p`) se añadiría entero, así que propón separar esos cambios a mano.
```

## CLAUDE.md

```markdown
@AGENTS.md

# Específico de Claude Code

- {{Si se fija modelo: "El modelo (`<modelo>`) y la atribución de commits están en `.claude/settings.json`. No los cambies." Si no: "La atribución de commits está en `.claude/settings.json`. No la cambies."}}
- Para cualquier tarea no trivial, trabaja primero en modo plan.{{Con `opusplan`: " Con `opusplan`, el plan lo hace Opus y la ejecución Sonnet."}}
- {{MCPs: "Usa el MCP `vaadin` para consultar la documentación de Vaadin antes de suponer APIs." / "Usa el MCP `playwright` para comprobar en el navegador los cambios de interfaz."}}
```

Añade aquí solo lo que no tenga sentido para opencode. Si dudas, va en AGENTS.md.

## .claude/settings.json

Se versiona con el repo.

```json
{
  "model": "{{MODELO_CLAUDE}}",
  "attribution": {
    "commit": "",
    "pr": ""
  },
  "permissions": {
    "allow": [
      "Bash(git status)",
      "Bash(git diff *)",
      "Bash(git log *)",
      "Bash(git show *)",
      "Bash(ls *)",
      "Bash(gh pr view *)",
      "Bash(gh pr list *)",
      "Bash(gh pr diff *)",
      "Bash(gh issue view *)",
      "Bash(gh issue list *)"
    ]
  },
  "enabledMcpjsonServers": []
}
```

- `model`: el de las preferencias (por defecto `opusplan`). Si no quiere fijarlo, elimina la clave. Como el archivo se versiona, el modelo fijado se aplica también a quien clone el proyecto.
- `attribution` con cadenas vacías quita el `Co-Authored-By` de commits y el pie de las PR.
- Añade a `allow` los comandos de build, test y lint del stack (de su referencia). Nada de `git add`, `git commit`, `git push`, `git reset` ni nada destructivo: quedan con confirmación.
- `enabledMcpjsonServers`: los servidores de `.mcp.json`, para que no pida aprobarlos en cada proyecto. Sin MCPs, elimina la clave.

Los ajustes personales van en `.claude/settings.local.json`, ya ignorado en el `.gitignore` base.

## MCPs: un catálogo, un archivo por agente

Cada agente lee los MCPs de un archivo y formato distintos. Elige los servidores del catálogo y escríbelos, con los mismos nombres, en el archivo de **cada agente elegido**. Todos se versionan.

| Servidor | Tipo | Comando o URL |
| --- | --- | --- |
| `playwright` | local (stdio) | `npx -y @playwright/mcp@{{VERSION_PLAYWRIGHT_MCP}} --headless` |
| `vaadin` | remoto (HTTP) | `https://mcp.vaadin.com/docs` |

| Agente | Archivo |
| --- | --- |
| Claude Code y Copilot CLI | `.mcp.json` (Copilot también lo lee: ver `agentes-cli.md`) |
| opencode | `opencode.json` |
| Codex | `.codex/config.toml` |
| Antigravity CLI | `.agents/mcp_config.json` |

Si el usuario pide otro MCP, busca su configuración oficial en lugar de inventarla y añádelo a todos los archivos. Incluye solo los elegidos.

## .mcp.json

Solo si hay MCPs.

```json
{
  "mcpServers": {
    "playwright": {
      "command": "npx",
      "args": ["-y", "@playwright/mcp@{{VERSION_PLAYWRIGHT_MCP}}", "--headless"]
    },
    "vaadin": {
      "type": "http",
      "url": "https://mcp.vaadin.com/docs"
    }
  }
}
```

- **playwright**: `--headless` porque el contenedor no tiene pantalla. Versión fijada (clave `playwright-mcp` de `versiones.sh`), no `@latest`: el navegador de `post-create.sh` debe ser el de la versión de Playwright de ese MCP, y con `@latest` dejarían de coincidir con la siguiente versión (ver `devcontainer.md`). Se actualizan los dos a la vez.
- **vaadin**: servidor HTTP oficial con la documentación de Vaadin. El del catálogo de add-ons (`vaadin-directory`, `https://vaadin.com/directory/mcp`, también `"type": "http"`) solo si el usuario lo pide.

## opencode.json

Solo si hay MCPs: opencode no lee `.mcp.json`, sino `mcp.servers` de su propio archivo. Mismos servidores, en su formato:

```json
{
  "$schema": "https://opencode.ai/config.json",
  "mcp": {
    "servers": {
      "playwright": {
        "type": "local",
        "command": ["npx", "-y", "@playwright/mcp@{{VERSION_PLAYWRIGHT_MCP}}", "--headless"]
      },
      "vaadin": {
        "type": "remote",
        "url": "https://mcp.vaadin.com/docs",
        "oauth": false
      }
    }
  }
}
```

- `command` es un array con el ejecutable y sus argumentos (no `command` + `args` como en `.mcp.json`).
- Los servidores remotos usan OAuth por defecto; el de documentación de Vaadin no lo necesita, de ahí `"oauth": false`.
- Para desactivar un servidor se usa `"disabled": true` (no existe `enabled`).
- Es JSON estricto: sin comentarios ni comas finales. Si el usuario prefiere comentarios, opencode también acepta `opencode.jsonc`.
- Formato de opencode v2, según su documentación (`opencode.ai/docs/mcp-servers`).

## .codex/config.toml

Solo si hay MCPs y se eligió Codex.

```toml
# MCPs para Codex. Solo se cargan si el proyecto es de confianza (Codex lo pregunta la primera vez).
[mcp_servers.playwright]
command = "npx"
args = ["-y", "@playwright/mcp@{{VERSION_PLAYWRIGHT_MCP}}", "--headless"]

[mcp_servers.vaadin]
url = "https://mcp.vaadin.com/docs"
```

- Local: `command` y `args`. Remoto (HTTP con streaming): `url`.
- Para desactivar uno sin borrarlo: `enabled = false`.
- No pongas aquí `cli_auth_credentials_store`: es configuración de usuario y va en `~/.codex/config.toml` (ver `agentes-cli.md`).

## .agents/mcp_config.json

Solo si hay MCPs y se eligió Antigravity CLI.

```json
{
  "mcpServers": {
    "playwright": {
      "command": "npx",
      "args": ["-y", "@playwright/mcp@{{VERSION_PLAYWRIGHT_MCP}}", "--headless"]
    },
    "vaadin": {
      "serverUrl": "https://mcp.vaadin.com/docs"
    }
  }
}
```

- Los remotos usan `serverUrl`, no `url` como los demás agentes.
- Para desactivar uno: `"disabled": true`.
