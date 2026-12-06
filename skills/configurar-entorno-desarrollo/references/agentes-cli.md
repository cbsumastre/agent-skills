# Agentes opcionales: Codex, Antigravity CLI y GitHub Copilot CLI

Claude Code (feature `claude-code`) y opencode (Dockerfile) van por defecto y ya están en las plantillas. Este archivo explica qué añadir por cada agente opcional elegido en el paso 2.

Datos comprobados en la documentación oficial de cada agente el 2026-11-12. Lo que no se pudo comprobar está marcado como **pendiente de probar**: díselo al usuario en el resumen.

## Lo común

- **Instrucciones.** Los tres leen `AGENTS.md` de la raíz del proyecto.
- **Skills del proyecto.** Los tres leen `.agents/skills/`, la ruta común de Agent Skills.
- **Login persistente.** Cada agente guarda su login y su configuración en una carpeta de `$HOME`, que se pierde al reconstruir el contenedor. Por eso se monta un volumen por proyecto, `<nombre>-<agente>-config`, como el de Claude Code. Cada agente añade tres cosas al compose (`.devcontainer/docker-compose.yaml`):
  - el montaje, en `volumes:` del servicio `dev` (`{{VOLUMENES_AGENTES}}`);
  - la declaración del volumen con su nombre, en `volumes:` de primer nivel (`{{VOLUMENES_AGENTES_DECLARADOS}}`);
  - sus variables, en `environment` del servicio `dev` (`{{ENV_AGENTES}}`).

  Los fragmentos de abajo van sin sangría: al copiarlos, usa la de las líneas vecinas del compose. Docker crea esos volúmenes como root, así que en `post-create.sh` hay que pasarlos a `vscode`.
- **Instalación.** Codex y Copilot se instalan con npm en `post-create.sh`, cuando la feature de node ya ha puesto Node, con la versión fijada de `scripts/versiones.sh`. Antigravity no permite fijarla (ver su sección).
- **Commits.** Los hace siempre el usuario, y AGENTS.md lo dice. Además, cada agente se configura sin atribución en los commits.

## Codex (OpenAI)

**`{{VOLUMENES_AGENTES}}`:**

```yaml
# Login y config de Codex entre reconstrucciones
- codex-config:/home/vscode/.codex
```

**`{{VOLUMENES_AGENTES_DECLARADOS}}`:**

```yaml
codex-config:
  name: "{{NOMBRE}}-codex-config"
```

**`{{ENV_AGENTES}}`:**

```yaml
# Raíz de config, login, logs y sesiones de Codex: la carpeta del volumen de arriba
CODEX_HOME: /home/vscode/.codex
```

**`{{PASOS_AGENTES}}`:**

```bash
echo "==> Codex"
sudo chown -R vscode:vscode /home/vscode/.codex 2>/dev/null || true
npm install -g @openai/codex@{{VERSION_CODEX}} || true
# En el contenedor no hay keyring del sistema: el login se guarda en un archivo del volumen.
# Debe ser una clave de primer nivel, así que va al principio de config.toml.
CFG=/home/vscode/.codex/config.toml
if ! grep -q '^cli_auth_credentials_store' "$CFG" 2>/dev/null; then
  { echo 'cli_auth_credentials_store = "file"'; cat "$CFG" 2>/dev/null || true; } > "$CFG.tmp" && mv "$CFG.tmp" "$CFG"
fi
```

**Login.** Ejecutar `codex` y elegir "Sign in with ChatGPT". La redirección del navegador vuelve a `localhost` en el puerto que abre Codex; VS Code reenvía ese puerto al detectarlo, así que debería llegar al contenedor (**pendiente de probar**). Alternativas:

- `codex login --device-auth`, en beta: el usuario tiene que activarlo en los ajustes de seguridad de ChatGPT;
- una API key.

**MCPs.** Van en `.codex/config.toml` del proyecto (ver `agentes.md`). Codex solo los carga si el proyecto es de confianza, y lo pregunta la primera vez.

**Atribución.** Depende de la cuenta de ChatGPT: no hay nada que configurar en el proyecto.

## Antigravity CLI (Google, comando `agy`)

**`{{VOLUMENES_AGENTES}}`:**

```yaml
# Config de Antigravity CLI (~/.gemini/antigravity-cli/settings.json) y sus skills de usuario
- gemini-config:/home/vscode/.gemini
```

**`{{VOLUMENES_AGENTES_DECLARADOS}}`:**

```yaml
gemini-config:
  name: "{{NOMBRE}}-gemini-config"
```

**`{{ENV_AGENTES}}`:** solo si el usuario quiere usar una API key (ver "Login"):

```yaml
# La clave se lee del entorno del anfitrión al crear el contenedor: nunca se escribe en el repo
GEMINI_API_KEY: ${GEMINI_API_KEY:-}
```

**`{{PASOS_AGENTES}}`:**

```bash
echo "==> Antigravity CLI"
sudo chown -R vscode:vscode /home/vscode/.gemini 2>/dev/null || true
# Instalador oficial: deja agy en ~/.local/bin. Es el único agente sin versión fijada: su
# documentación no ofrece forma de fijarla (comprobado el 2026-11-12), así que cada creación del
# contenedor instala la última. El binario no está en el volumen y se reinstala cada vez.
curl -fsSL https://antigravity.google/cli/install.sh | bash || true
```

**Versión.** Sin fijar (ver el comentario de arriba). Díselo al usuario en el resumen: dos reconstrucciones pueden instalar versiones distintas.

**Login.** **Pendiente de probar** en el contenedor. Antigravity guarda los tokens de la cuenta en el keyring del sistema (Secret Service por dbus), que un devcontainer no tiene. Opciones documentadas:

- **Cuenta de Google:** iniciar sesión de forma interactiva. En remoto imprime una URL; se abre en el navegador del anfitrión y se pega el código que devuelve. Puede no persistir entre reconstrucciones.
- **API key de Gemini:** poner `"modelProvider": "gemini"` en `~/.gemini/antigravity-cli/settings.json` (dentro del volumen) y exportar `GEMINI_API_KEY` en el anfitrión. Solo la variable no basta.

**MCPs.** Van en `.agents/mcp_config.json` del proyecto (ver `agentes.md`).

## GitHub Copilot CLI

**`{{VOLUMENES_AGENTES}}`:**

```yaml
# Login, sesiones y config de Copilot CLI entre reconstrucciones
- copilot-config:/home/vscode/.copilot
```

**`{{VOLUMENES_AGENTES_DECLARADOS}}`:**

```yaml
copilot-config:
  name: "{{NOMBRE}}-copilot-config"
```

**`{{ENV_AGENTES}}`:**

```yaml
COPILOT_HOME: /home/vscode/.copilot
```

**`{{PASOS_AGENTES}}`:**

```bash
echo "==> GitHub Copilot CLI"
sudo chown -R vscode:vscode /home/vscode/.copilot 2>/dev/null || true
npm install -g @github/copilot@{{VERSION_COPILOT}} || true
# Que no añada "Co-authored-by: Copilot" a los commits.
S=/home/vscode/.copilot/settings.json
[ -f "$S" ] || echo '{ "includeCoAuthoredBy": false }' > "$S"
```

**Login.** Con `/login` la primera vez que se abre `copilot`. Como alternativa, un token personal de grano fino con el permiso "Copilot Requests" en `COPILOT_GITHUB_TOKEN`, que se pasa desde el anfitrión con `COPILOT_GITHUB_TOKEN: ${COPILOT_GITHUB_TOKEN:-}` en `environment` del servicio `dev`.

**MCPs.** Copilot lee el mismo `.mcp.json` que Claude Code, y también `.github/mcp.json`; si ambos existen, gana `.mcp.json`. Los ejemplos oficiales añaden `"type"` y `"tools": ["*"]` a cada servidor. Que acepte el formato de Claude sin esos campos está **pendiente de probar**: si Copilot no ve los servidores, añádelos en `.github/mcp.json` con su formato. Solo se cargan en carpetas de confianza.

**Instrucciones.** Además de `AGENTS.md`, Copilot lee `CLAUDE.md`. No pasa nada: el `CLAUDE.md` generado solo importa AGENTS.md y añade notas de Claude.
