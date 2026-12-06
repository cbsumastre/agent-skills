#!/usr/bin/env bash
# Se ejecuta una vez al crear el dev container.
set -uo pipefail

echo "==> Preparando el entorno de agent-skills"

# El volumen de Claude Code se crea como root: lo pasamos al usuario vscode.
# Sin -R a ciegas: ~/.claude/skills es un bind mount del repo (archivos del anfitrión) y no se toca.
sudo find /home/vscode/.claude -path /home/vscode/.claude/skills -prune -o -exec chown vscode:vscode {} + 2>/dev/null || true
sudo chown vscode:vscode /home/vscode/.claude/skills 2>/dev/null || true

# Los directorios padre de los bind mounts de opencode los crea Docker como root.
# chown sin -R: el contenido es del anfitrión y no se toca.
sudo chown vscode:vscode /home/vscode/.config /home/vscode/.local /home/vscode/.local/share /home/vscode/.local/state 2>/dev/null || true

# El volumen de GitHub CLI también se crea como root; su contenido es solo del contenedor.
sudo chown -R vscode:vscode /home/vscode/.config/gh 2>/dev/null || true

# ~/.agents (padre del bind mount de skills/) lo crea Docker como root; chown sin -R.
sudo chown vscode:vscode /home/vscode/.agents 2>/dev/null || true

chmod +x scripts/*.sh 2>/dev/null || true
mkdir -p pruebas tmp



echo
echo "==> Listo. Skills disponibles para los agentes de este contenedor:"
ls -1 /home/vscode/.claude/skills 2>/dev/null || true
