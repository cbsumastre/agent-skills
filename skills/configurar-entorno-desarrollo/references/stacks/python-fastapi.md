# Python con FastAPI y uv

APIs en Python, y también IA o datos (LangChain, LlamaIndex…). `uv` gestiona Python, el entorno virtual y las dependencias.

## devcontainer

- Features: solo las comunes. El Dockerfile ya trae un `python3` del sistema para herramientas, pero el proyecto usa el Python que instala `uv`, con la versión fijada en `pyproject.toml` y `.python-version`.
- Extensiones: `ms-python.python`, `charliermarsh.ruff`.
- post-create (`{{PASOS_DEL_STACK}}`):

  ```bash
  echo "==> uv"
  # Instalador oficial: deja uv y uvx en ~/.local/bin. Se reinstala en cada creación del contenedor.
  curl -LsSf https://astral.sh/uv/install.sh | sh || true
  [ -f pyproject.toml ] && ~/.local/bin/uv sync || true
  ```

## Generar la aplicación (dentro del contenedor)

```bash
uv init --no-package
uv add fastapi --extra standard
```

`uv init` trabaja en la carpeta actual. Después, revisa con `git status` que no ha modificado archivos generados por este skill (`.gitignore`, `README.md`…); si lo ha hecho, recupera lo que haga falta y combina (regla común de `devcontainer.md`).

## PWA

FastAPI aquí es backend: la PWA es del frontend que lo consuma.

## IA

Si el proyecto usa IA (LangChain, LlamaIndex, el cliente de un proveedor…):

- **Ollama en el anfitrión:** `references/ollama.md` (conexión, configuración en Linux y cliente de Python).
- **Proveedores de pago** (OpenAI, Anthropic…): la clave llega del anfitrión por el compose (`OPENAI_API_KEY: ${OPENAI_API_KEY:-}`), nunca en el repo ni en un `.env` versionado.
- **Dependencias:** con `uv add`, comprobando el nombre del paquete en su documentación (por ejemplo, `langchain-ollama` o `langchain-openai` para LangChain).
- **Convenciones para AGENTS.md:** los prompts en archivos o constantes con nombre, no concatenados por el código; el cliente del modelo se crea en un solo sitio y se inyecta (dependencias de FastAPI); los tests no llaman al modelo real (se sustituye por un doble), porque son lentos, no son deterministas y pueden costar dinero.

## AGENTS.md

- **Comandos:**
  - `uv run fastapi dev` (desarrollo con recarga, en `http://localhost:8000`, y documentación en `/docs`);
  - `uv add <paquete>` (nunca `pip install`: lo dejaría fuera de `pyproject.toml` y `uv.lock`);
  - `uv run pytest`;
  - `uv run ruff check` y `uv run ruff format`.
- **Convenciones:** tipado en todas las funciones, modelos con Pydantic, dependencias en `pyproject.toml` y `uv.lock` versionado.

## Permisos en .claude/settings.json

`"Bash(uv run *)"`, `"Bash(uv add *)"`, `"Bash(uv sync *)"`.

## .gitignore

La base común más: `.venv/`, `__pycache__/`, `*.pyc`, `.pytest_cache/`, `.ruff_cache/`, `dist/`.
