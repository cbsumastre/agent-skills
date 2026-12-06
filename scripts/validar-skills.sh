#!/usr/bin/env bash
# Comprueba que todos los skills del repo cumplen la especificación de Agent Skills y que están
# dados de alta para publicarse. Lo ejecuta el workflow de GitHub Actions en cada push y PR, y se
# puede lanzar a mano antes de hacer commit:
#
#   bash scripts/validar-skills.sh            # solo valida si el repo es público
#   bash scripts/validar-skills.sh --forzar   # valida aunque no lo sea
#
# Bash portable (también bash 3.2 de macOS): solo sed, grep, wc y curl. jq es opcional: si no
# está, se salta la comprobación de sintaxis JSON (en GitHub Actions sí está).

set -u
cd "$(dirname "$0")/.." || exit 1

# Mientras el repo no sea público no se publica nada, así que no hay nada que validar.
# En GitHub Actions la visibilidad llega en REPO_PRIVADO (del evento, sin llamar a la API: los
# runners comparten IP y el límite de la API sin autenticar es de 60 peticiones por hora). Fuera de
# Actions se deduce de origin: la API pública de GitHub responde 200 solo si el repo es público
# (404 si es privado o no existe). Sin remoto, sin red o fuera de GitHub cuenta como no público.
repo_publico() {
  if [ -n "${REPO_PRIVADO:-}" ]; then
    [ "$REPO_PRIVADO" = false ]
    return
  fi
  url=$(git remote get-url origin 2>/dev/null) || return 1
  repo=$(echo "$url" | sed -n 's#^.*github\.com[:/]\([^/]*/[^/]*\)$#\1#p' | sed 's/\.git$//')
  [ -n "$repo" ] || return 1
  codigo=$(curl -s -o /dev/null -w '%{http_code}' --max-time 10 "https://api.github.com/repos/$repo")
  [ "$codigo" = 200 ]
}

if [ "${1:-}" != --forzar ] && ! repo_publico; then
  echo "El repo no es público: no se valida nada (usa --forzar para validar igualmente)."
  exit 0
fi

errores=0
error() { echo "✗ $*"; errores=$((errores + 1)); }
aviso() { echo "! $*"; }

# Devuelve el valor de un campo de primer nivel del frontmatter (sin comillas).
campo() {
  sed -n '2,/^---$/p' "$1" | sed -n "s/^$2: *//p" | head -1 | sed 's/^"\(.*\)"$/\1/'
}

# metadata.version: el campo "version" sangrado dentro del bloque metadata.
version() {
  sed -n '2,/^---$/p' "$1" | sed -n '/^metadata:/,/^[^ ]/p' |
    sed -n 's/^  version: *//p' | head -1 | sed 's/^"\(.*\)"$/\1/'
}

for dir in skills/*/; do
  nombre=$(basename "$dir")
  # synced/ son las skills de claude.ai que Claude Code sincroniza en esta carpeta dentro del
  # contenedor, y find-skills es un skill de terceros que instala npx skills: no son de este
  # repo (están en .gitignore).
  case "$nombre" in synced|find-skills) continue ;; esac

  skill="$dir/SKILL.md"
  if [ ! -f "$skill" ]; then
    error "$nombre: falta SKILL.md"
    continue
  fi

  # Frontmatter: la primera línea es --- y hay otro --- que lo cierra.
  if [ "$(sed -n '1p' "$skill")" != "---" ] || [ "$(sed -n '2,$p' "$skill" | grep -c '^---$')" -lt 1 ]; then
    error "$nombre: el frontmatter debe empezar y terminar con ---"
    continue
  fi

  # name: igual a la carpeta, minúsculas, dígitos y guiones, sin guiones dobles ni en los extremos.
  name=$(campo "$skill" name)
  [ "$name" = "$nombre" ] || error "$nombre: name ('$name') no coincide con la carpeta"
  if ! echo "$name" | grep -Eq '^[a-z0-9]+(-[a-z0-9]+)*$' || [ ${#name} -gt 64 ]; then
    error "$nombre: name debe ir en minúsculas con guiones simples y tener 64 caracteres como máximo"
  fi

  # description: se cuentan bytes, más estricto que caracteres (… o ñ ocupan varios bytes), para
  # que el resultado no dependa del locale. Si cabe en 1024 bytes, cabe en 1024 caracteres.
  descripcion=$(campo "$skill" description)
  bytes=$(printf %s "$descripcion" | wc -c | tr -d ' ')
  if [ -z "$descripcion" ]; then
    error "$nombre: falta description"
  elif [ "$bytes" -gt 1024 ]; then
    error "$nombre: description ocupa $bytes bytes (máximo 1024)"
  elif [ "$bytes" -gt 950 ]; then
    aviso "$nombre: description ocupa $bytes bytes, cerca del límite de 1024"
  fi

  [ -n "$(campo "$skill" license)" ] || error "$nombre: falta license"

  # metadata.version: el workflow publica una release por cada versión nueva.
  [ -n "$(version "$skill")" ] || error "$nombre: falta metadata.version"

  # Sintaxis de los scripts de shell del skill.
  for sh in $(find "$dir" -name '*.sh'); do
    bash -n "$sh" || error "$nombre: error de sintaxis en $sh"
  done

  # Alta en el marketplace de Claude Code: sin entrada, no se puede instalar como plugin.
  grep -q "\"./skills/$nombre\"" .claude-plugin/marketplace.json ||
    error "$nombre: falta su entrada en .claude-plugin/marketplace.json"

  # En skills.sh.json es opcional: sin grupo, aparece al final de la página del repo.
  grep -q "\"$nombre\"" skills.sh.json || aviso "$nombre: no está en ningún grupo de skills.sh.json"
done

if command -v jq >/dev/null 2>&1; then
  for json in .claude-plugin/marketplace.json skills.sh.json; do
    jq empty "$json" 2>/dev/null || error "$json: JSON no válido"
  done
fi

if [ "$errores" -gt 0 ]; then
  echo "$errores error(es)"
  exit 1
fi
echo "✓ Skills correctos"
