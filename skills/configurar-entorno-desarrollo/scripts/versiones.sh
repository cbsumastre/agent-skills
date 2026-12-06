#!/usr/bin/env bash
# Consulta las últimas versiones estables de las herramientas que fijan las plantillas.
# Se ejecuta en el anfitrión, que puede no tener jq ni Python: solo usa bash, curl, grep, sed y sort.
# Salida: una línea "clave=valor" por herramienta; si una fuente falla, "clave=" (vacío) y un aviso
# por stderr. Así el skill sabe qué valor usar y cuándo debe caer al respaldo de la plantilla.
#
# Uso: bash scripts/versiones.sh [clave ...]   (sin argumentos, todas)
#   La clave playwright da la versión que usa el último MCP; para la de un MCP ya fijado en un
#   proyecto: PLAYWRIGHT_MCP=<versión> bash scripts/versiones.sh playwright
set -uo pipefail

UA="configurar-entorno-desarrollo-skill"
fetch() { curl -fsSL --max-time 20 -A "$UA" "$1" 2>/dev/null; }

# Versión "latest" de un paquete npm (los CLI de Codex y Copilot se instalan por npm).
npm_latest() { fetch "https://registry.npmjs.org/$1/latest" | grep -o '"version":"[^"]*"' | head -1 | cut -d'"' -f4; }

# Mayor de la última etiqueta "<N>-alpine" de una imagen oficial de Docker Hub.
docker_major_alpine() {
  fetch "https://hub.docker.com/v2/repositories/library/$1/tags?page_size=100&name=-alpine" \
    | grep -oE '"name":"[0-9]+-alpine"' | grep -oE '[0-9]+' | sort -n | tail -1
}

opencode() { fetch https://opencode.ai/update/api/latest/cli/npm | grep -o '"version":"[^"]*"' | head -1 | cut -d'"' -f4; }

# Mayor de la última LTS de Node: index.json va de más nuevo a más viejo; la primera entrada
# con "lts" distinto de false es la LTS más reciente.
node_lts() {
  fetch https://nodejs.org/dist/index.json | tr '{' '\n' | grep -v '"lts":false' \
    | grep -oE '"version":"v[0-9]+' | head -1 | grep -oE '[0-9]+$'
}

java_lts() { fetch https://api.adoptium.net/v3/info/available_releases | grep -oE '"most_recent_lts": *[0-9]+' | grep -oE '[0-9]+$'; }

# Initializr usa IDs internos con sufijo (4.1.2.RELEASE): se quita para dar la versión real.
spring_boot() {
  fetch https://start.spring.io/metadata/client \
    | tr -d '\n ' | grep -oE '"bootVersion":\{[^}]*"default":"[^"]*"' | grep -oE '"default":"[^"]*"' | cut -d'"' -f4 \
    | sed 's/\.RELEASE$//'
}

go_version() { fetch "https://go.dev/VERSION?m=text" | head -1 | sed 's/^go//'; }

# Plataforma Quarkus recomendada: la primera de los streams de code.quarkus.io.
quarkus() { fetch https://code.quarkus.io/api/streams | grep -oE '"platformVersion":"[^"]*"' | head -1 | cut -d'"' -f4; }

# Versión exacta de "playwright" de la que depende una versión del MCP de Playwright. El navegador se
# instala con esa misma versión (npx playwright@<v> install chromium): si no coinciden, el MCP busca
# una revisión de Chromium distinta de la instalada y no la encuentra. Sin argumento, la del último MCP.
playwright_del_mcp() {
  v=${1:-$(npm_latest @playwright/mcp)}
  [ -n "$v" ] || return 0
  fetch "https://registry.npmjs.org/@playwright/mcp/$v" | grep -oE '"playwright":"[^"]*"' | head -1 | cut -d'"' -f4
}

# Sin arrays asociativos (declare -A): macOS trae bash 3.2 y el anfitrión puede ser un Mac.
ORDEN="opencode node java spring-boot quarkus go postgres redis codex copilot playwright-mcp playwright skills devcontainers-cli"

consultar() {
  case "$1" in
    opencode)    opencode ;;
    node)        node_lts ;;
    java)        java_lts ;;
    spring-boot) spring_boot ;;
    quarkus)     quarkus ;;
    go)          go_version ;;
    postgres)    docker_major_alpine postgres ;;
    redis)       docker_major_alpine redis ;;
    codex)       npm_latest @openai/codex ;;
    copilot)     npm_latest @github/copilot ;;
    playwright-mcp) npm_latest @playwright/mcp ;;
    playwright)  playwright_del_mcp "${PLAYWRIGHT_MCP:-}" ;;
    skills)      npm_latest skills ;;
    devcontainers-cli) npm_latest @devcontainers/cli ;;
    *)           return 2 ;;
  esac
}

# shellcheck disable=SC2086 # se quiere partir ORDEN en palabras
[ $# -eq 0 ] && set -- $ORDEN

for clave in "$@"; do
  valor=$(consultar "$clave"); rc=$?
  if [ $rc -eq 2 ]; then
    echo "Aviso: clave desconocida '$clave'. Válidas: $ORDEN" >&2
    continue
  fi
  [ -z "$valor" ] && echo "Aviso: no se pudo consultar '$clave' (sin red o la fuente cambió): usa el valor de respaldo." >&2
  echo "$clave=$valor"
done
