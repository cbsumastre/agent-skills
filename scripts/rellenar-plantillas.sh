#!/usr/bin/env bash
# Rellena las plantillas de skills/configurar-entorno-desarrollo/assets para una combinación fija, sin agente,
# para comprobar que las plantillas construyen (lo usa el job "devcontainer" del workflow).
#
# Prueba las plantillas, no lo que genera el agente al combinarlas: para eso,
# scripts/probar-devcontainer.sh sobre una carpeta de pruebas/ generada con el skill.
#
#   bash scripts/rellenar-plantillas.sh <combinación> <carpeta destino>
#
# Combinaciones:
#   base       solo la base común (Node, Claude Code, opencode, gh)
#   servicios  la base + Postgres + Redis (fragmentos de assets/servicios/)
#   java       la base + feature java y la caché de Maven del anfitrión (como references/stacks/spring-boot.md)
#
# Bash portable (también bash 3.2 de macOS): solo sed, awk, grep y cp.

set -euo pipefail

combinacion=${1:-}
destino=${2:-}
case "$combinacion" in
  base|servicios|java) ;;
  *) echo "Uso: bash scripts/rellenar-plantillas.sh <base|servicios|java> <carpeta destino>" >&2; exit 2 ;;
esac
[ -n "$destino" ] || { echo "Falta la carpeta destino." >&2; exit 2; }

raiz=$(cd "$(dirname "$0")/.." && pwd)
skill="$raiz/skills/configurar-entorno-desarrollo"
assets="$skill/assets"
nombre="prueba-$combinacion"
nombre_bd=$(echo "$nombre" | tr '-' '_')

rm -rf "$destino"
dc="$destino/.devcontainer"
mkdir -p "$dc"
cp "$assets/devcontainer.base.jsonc" "$dc/devcontainer.json"
cp "$assets/docker-compose.yaml" "$assets/Dockerfile" "$assets/post-create.sh" "$dc/"

# Versiones actuales, como haría el skill en el paso 3. Si alguna sale vacía (sin red), se para:
# probar con un valor inventado no demostraría nada.
v_opencode=; v_node=; v_java=; v_postgres=; v_redis=
while IFS= read -r linea; do
  clave=${linea%%=*}; valor=${linea#*=}
  [ -n "$valor" ] || { echo "No se pudo consultar la versión de '$clave'." >&2; exit 1; }
  case "$clave" in
    opencode) v_opencode=$valor ;;
    node)     v_node=$valor ;;
    java)     v_java=$valor ;;
    postgres) v_postgres=$valor ;;
    redis)    v_redis=$valor ;;
  esac
done <<EOF
$(bash "$skill/scripts/versiones.sh" opencode node java postgres redis)
EOF

fragmentos=$(mktemp -d)
trap 'rm -rf "$fragmentos"' EXIT

# Sustituye la línea de comentario que solo contiene {{MARCADOR}} por el contenido de un archivo.
insertar() { # <archivo> <MARCADOR> <archivo con el contenido>
  awk -v m="{{$2}}" -v f="$3" '
    index($0, m) && $0 ~ /^[[:space:]]*(\/\/|#)[[:space:]]*\{\{[A-Z_]+\}\}[[:space:]]*$/ {
      while ((getline l < f) > 0) print l
      close(f)
      next
    }
    { print }' "$1" > "$1.tmp"
  mv "$1.tmp" "$1"
}

if [ "$combinacion" = servicios ]; then
  # El bloque de cada servicio, sin las líneas de comentario de cabecera del fragmento.
  for s in postgres redis; do sed '/^#/d' "$assets/servicios/$s.yaml"; echo; done > "$fragmentos/servicios"
  cat > "$fragmentos/volumenes" <<'EOF'
  postgres-data:
    name: "{{NOMBRE}}_postgres-data"
  redis-data:
    name: "{{NOMBRE}}_redis-data"
EOF
  cat > "$fragmentos/variables" <<'EOF'
      DATABASE_URL: postgresql://dev:dev@postgres:5432/{{NOMBRE_BD}}
      REDIS_URL: redis://redis:6379
EOF
  insertar "$dc/docker-compose.yaml" SERVICIOS "$fragmentos/servicios"
  insertar "$dc/docker-compose.yaml" VOLUMENES_SERVICIOS "$fragmentos/volumenes"
  insertar "$dc/docker-compose.yaml" VARIABLES "$fragmentos/variables"
fi

if [ "$combinacion" = java ]; then
  # Los mismos bloques que references/stacks/spring-boot.md: si cambian allí, cámbialos aquí.
  cat > "$fragmentos/features" <<'EOF'
    "ghcr.io/devcontainers/features/java:1": {
      "version": "{{VERSION_JAVA}}",
      "jdkDistro": "tem",
      "installMaven": true
    },
EOF
  echo '    "ghcr.io/devcontainers/features/java",' > "$fragmentos/orden"
  echo '  "initializeCommand": "mkdir -p \"$HOME/.m2\"",' > "$fragmentos/init"
  echo '      - ${HOME}/.m2:/home/vscode/.m2' > "$fragmentos/montajes"
  insertar "$dc/devcontainer.json" FEATURES_DEL_STACK "$fragmentos/features"
  insertar "$dc/devcontainer.json" ORDEN_DEL_STACK "$fragmentos/orden"
  insertar "$dc/devcontainer.json" INITIALIZE_COMMAND "$fragmentos/init"
  insertar "$dc/docker-compose.yaml" MONTAJES_DEL_STACK "$fragmentos/montajes"
fi

# El resto de marcadores de línea no tiene contenido en estas combinaciones: se borran, como dice
# references/devcontainer.md. Luego, los marcadores de valor.
for f in "$dc"/*; do
  sed -E \
    -e '/^[[:space:]]*(\/\/|#)[[:space:]]*\{\{[A-Z_]+\}\}[[:space:]]*$/d' \
    -e "s/\{\{NOMBRE\}\}/$nombre/g" \
    -e "s/\{\{NOMBRE_BD\}\}/$nombre_bd/g" \
    -e "s#\{\{ZONA_HORARIA\}\}#Europe/Madrid#g" \
    -e "s/\{\{VERSION_OPENCODE\}\}/$v_opencode/g" \
    -e "s/\{\{VERSION_NODE\}\}/$v_node/g" \
    -e "s/\{\{VERSION_JAVA\}\}/$v_java/g" \
    -e "s/\{\{VERSION_POSTGRES\}\}/$v_postgres/g" \
    -e "s/\{\{VERSION_REDIS\}\}/$v_redis/g" \
    "$f" > "$f.tmp"
  mv "$f.tmp" "$f"
done
chmod +x "$dc/post-create.sh"

echo "Plantillas rellenadas ($combinacion) en $destino"
