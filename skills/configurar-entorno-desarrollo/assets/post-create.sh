#!/usr/bin/env bash
# Se ejecuta una vez al crear el dev container.
# Sin "set -e": si un paso falla, el contenedor debe arrancar igualmente y el usuario ve cuál falló.
set -uo pipefail

echo "==> Preparando el entorno de {{NOMBRE}}"

# Los volúmenes de los agentes y de GitHub CLI los crea Docker como root: se pasan al usuario vscode.
sudo chown -R vscode:vscode /home/vscode/.claude /home/vscode/.config/gh \
  /home/vscode/.config/opencode /home/vscode/.local/share/opencode /home/vscode/.local/state/opencode \
  2>/dev/null || true

# Docker también crea como root las carpetas padre de esos volúmenes (~/.config, ~/.local…), y sin
# esto las herramientas no pueden escribir en ellas. Sin -R: el contenido ya se ha tratado arriba.
sudo chown vscode:vscode /home/vscode/.config /home/vscode/.local /home/vscode/.local/share \
  /home/vscode/.local/state 2>/dev/null || true

# Convención: los scripts del proyecto viven en scripts/. En un proyecto vacío no hace nada.
chmod +x scripts/*.sh 2>/dev/null || true

# Carpeta de temporales de los agentes (ver AGENTS.md). Normalmente ya existe por tmp/.gitkeep.
mkdir -p tmp

# {{PASOS_AGENTES}}

# {{PASOS_DEL_STACK}}

# {{PASOS_SKILLS}}

echo
echo "==> Listo."
