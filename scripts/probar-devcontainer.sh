#!/usr/bin/env bash
# Comprueba un proyecto generado con configurar-entorno-desarrollo: que los archivos son válidos y que el
# devcontainer construye. Sirve para lo que genera el agente en pruebas/ y para las plantillas
# rellenadas por scripts/rellenar-plantillas.sh (job "devcontainer" del workflow).
#
#   bash scripts/probar-devcontainer.sh <carpeta del proyecto> [--sin-build]
#
# --sin-build hace solo las comprobaciones rápidas (sin construir la imagen).
#
# Necesita jq, Node (npx) y Docker con docker compose. Funciona en el devcontainer de este repo,
# que tiene docker-outside-of-docker, y en los runners de GitHub Actions.

set -uo pipefail

dir=${1:-}
[ -n "$dir" ] && [ -d "$dir/.devcontainer" ] || {
  echo "Uso: bash scripts/probar-devcontainer.sh <carpeta con .devcontainer/> [--sin-build]" >&2
  exit 2
}
dir=$(cd "$dir" && pwd)
build=true
[ "${2:-}" = --sin-build ] && build=false

raiz=$(cd "$(dirname "$0")/.." && pwd)
fallos=0
ok()    { echo "✓ $*"; }
fallo() { echo "✗ $*" >&2; fallos=$((fallos + 1)); }

# 1. Marcadores sin rellenar (fuera de dependencias y de git)
if grep -rn --exclude-dir=.git --exclude-dir=node_modules '{{' "$dir" >/dev/null 2>&1; then
  fallo "Quedan marcadores sin rellenar:"
  grep -rn --exclude-dir=.git --exclude-dir=node_modules '{{' "$dir" | head -20 >&2
else
  ok "Sin marcadores {{…}}"
fi

# 2. JSON estrictos
for f in .claude/settings.json .vscode/settings.json .mcp.json opencode.json .agents/mcp_config.json; do
  [ -f "$dir/$f" ] || continue
  if jq empty "$dir/$f" 2>/dev/null; then ok "$f"; else fallo "$f no es JSON válido"; fi
done

# 3. TOML de Codex (si hay Python 3.11+)
if [ -f "$dir/.codex/config.toml" ]; then
  if python3 -c 'import tomllib' 2>/dev/null; then
    if python3 -c 'import tomllib,sys; tomllib.load(open(sys.argv[1],"rb"))' "$dir/.codex/config.toml"; then
      ok ".codex/config.toml"
    else
      fallo ".codex/config.toml no es TOML válido"
    fi
  else
    echo "! Sin Python 3.11+: no se valida .codex/config.toml"
  fi
fi

# 4. Scripts
if bash -n "$dir/.devcontainer/post-create.sh"; then ok "post-create.sh"; else fallo "post-create.sh tiene errores de sintaxis"; fi

# 5. Compose (el que haya: docker-compose.yaml o compose.yaml)
compose=
for c in docker-compose.yaml compose.yaml; do
  [ -f "$dir/.devcontainer/$c" ] && compose="$dir/.devcontainer/$c"
done
if [ -z "$compose" ]; then
  fallo "No hay compose en .devcontainer/"
elif docker compose -f "$compose" config -q; then
  ok "$(basename "$compose")"
else
  fallo "$(basename "$compose") no es válido"
fi

# 6. devcontainer.json (JSONC) con el CLI oficial, en la versión de versiones.sh
cli=${DEVCONTAINERS_CLI:-$(bash "$raiz/skills/configurar-entorno-desarrollo/scripts/versiones.sh" devcontainers-cli 2>/dev/null | cut -d= -f2)}
[ -n "$cli" ] || { fallo "No se pudo consultar la versión de @devcontainers/cli"; exit 1; }
devcontainer() { npx -y "@devcontainers/cli@$cli" "$@"; }

if devcontainer read-configuration --workspace-folder "$dir" >/dev/null 2>&1; then
  ok "devcontainer.json"
else
  fallo "devcontainer.json no se puede leer:"
  devcontainer read-configuration --workspace-folder "$dir" 2>&1 | tail -20 >&2
fi

# 7. Build de la imagen (Dockerfile + features). No arranca el contenedor ni los servicios.
if $build && [ "$fallos" -eq 0 ]; then
  echo "==> Construyendo el devcontainer (puede tardar unos minutos)"
  if devcontainer build --workspace-folder "$dir"; then ok "Build del devcontainer"; else fallo "El build del devcontainer ha fallado"; fi
elif $build; then
  echo "! No se construye: corrige antes los fallos de arriba"
fi

echo
if [ "$fallos" -eq 0 ]; then echo "Todo correcto."; else echo "$fallos comprobaciones fallidas." >&2; exit 1; fi
