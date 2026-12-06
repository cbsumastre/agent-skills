#!/usr/bin/env bash
# Comprueba que la carpeta plan/ de un proyecto sigue el formato de planificar-proyecto, que es
# también el que lee implementar-plan. Detecta lo que rompería la implementación: rebanadas del mapa
# sin archivo, rebanadas listas con cosas por aclarar o sin tareas, ADRs citados que no existen o
# que aún no están decididos y marcadores de plantilla sin rellenar.
#
#   bash comprobar-plan.sh [carpeta del proyecto]   # por defecto, la actual
#
# Bash portable (también bash 3.2 de macOS): solo sed, grep, awk y ls. Termina con 1 si hay errores;
# los avisos (!) no hacen fallar, porque pueden ser intencionados.

set -u
proyecto=${1:-.}
plan="$proyecto/plan"
mapa="$plan/mapa.md"

errores=0
avisos=0
error() { echo "✗ $*"; errores=$((errores + 1)); }
aviso() { echo "! $*"; avisos=$((avisos + 1)); }

[ -d "$plan" ] || { echo "✗ No existe $plan"; exit 1; }
[ -f "$mapa" ] || { echo "✗ Falta $mapa"; exit 1; }

# Marcadores {{…}} de las plantillas que se quedaron sin rellenar.
marcadores=$(grep -rn '{{' "$plan" 2>/dev/null)
if [ -n "$marcadores" ]; then
  while IFS= read -r linea; do error "marcador sin rellenar: $linea"; done <<EOF
$marcadores
EOF
fi

# Estado de un ADR por su número de cuatro cifras (vacío si no existe). Ignora un posible comentario
# HTML al final de la línea.
estado_adr() {
  f=$(ls "$plan"/decisiones/"$1"-*.md 2>/dev/null | head -1)
  [ -n "$f" ] || return 0
  sed -n 's/^- Estado: *//p' "$f" | head -1 | sed 's/ *<!--.*//; s/ *$//'
}

# --- Rebanadas: la tabla de la sección "## Rebanadas" de mapa.md ---
# Filas que empiezan por "| <número> |". Columnas: Nº | Rebanada | Estado | Archivo.
filas=$(sed -n '/^## Rebanadas/,/^## /p' "$mapa" | grep -E '^\| *[0-9]+ *\|')
[ -n "$filas" ] || error "mapa.md: falta la sección '## Rebanadas' o su tabla está vacía"

en_curso=0
while IFS= read -r fila; do
  [ -n "$fila" ] || continue
  num=$(echo "$fila" | awk -F'|' '{gsub(/^ +| +$/, "", $2); print $2}')
  estado=$(echo "$fila" | awk -F'|' '{gsub(/^ +| +$/, "", $4); print $4}')
  archivo=$(echo "$fila" | grep -o 'rebanadas/[^)]*\.md' | head -1)

  case "$estado" in
    pendiente | "con forma" | "en curso" | hecha) ;;
    *) error "rebanada $num: estado '$estado' no válido (pendiente, con forma, en curso o hecha)"; continue ;;
  esac
  [ "$estado" = "en curso" ] && en_curso=$((en_curso + 1))

  # Una pendiente puede no tener archivo todavía (o tener un borrador con cosas por aclarar).
  if [ -z "$archivo" ]; then
    [ "$estado" = pendiente ] || error "rebanada $num ($estado): falta el enlace a su archivo en mapa.md"
    continue
  fi
  ruta="$plan/$archivo"
  if [ ! -f "$ruta" ]; then
    error "rebanada $num: no existe $archivo"
    continue
  fi
  [ "$estado" = pendiente ] && continue

  # Con forma, en curso o hecha: tiene que poder implementarse tal cual.
  grep -q '\[POR ACLARAR\]' "$ruta" && error "$archivo ($estado): quedan [POR ACLARAR]"
  total=$(grep -cE '^- \[[ xX]\] T[0-9]+' "$ruta")
  hechas=$(grep -cE '^- \[[xX]\] T[0-9]+' "$ruta")
  [ "$total" -gt 0 ] || error "$archivo ($estado): no tiene tareas con el formato '- [ ] T1 — …'"
  if [ "$estado" = hecha ] && grep -qE '^- \[ \]' "$ruta"; then
    error "$archivo: figura como hecha pero tiene tareas o criterios sin marcar"
  fi
  if [ "$estado" = "con forma" ] && [ "$hechas" -gt 0 ]; then
    aviso "$archivo: tiene tareas hechas pero figura como 'con forma' (¿está en curso?)"
  fi

  # Los ADRs que cita deben estar decididos: con uno en propuesta, aún no se sabe cómo hacerla.
  for ref in $(grep -o 'decisiones/[0-9]\{4\}-[a-z0-9-]*\.md' "$ruta" | sort -u); do
    n=$(echo "$ref" | sed 's#decisiones/\([0-9]\{4\}\).*#\1#')
    [ "$(estado_adr "$n")" = propuesta ] && error "$archivo ($estado): cita el ADR $n, que sigue en propuesta"
  done
done <<EOF
$filas
EOF

[ "$en_curso" -gt 1 ] && aviso "hay $en_curso rebanadas en curso; lo normal es una cada vez"

# Archivos de rebanada que el mapa no enlaza: nadie los encontraría.
for f in "$plan"/rebanadas/*.md; do
  [ -e "$f" ] || break
  grep -q "rebanadas/$(basename "$f")" "$mapa" || aviso "rebanadas/$(basename "$f") no aparece en mapa.md"
done

# --- ADRs: nombre, numeración consecutiva y estado válido ---
esperado=1
for f in "$plan"/decisiones/*.md; do
  [ -e "$f" ] || break
  base=$(basename "$f")
  num=$(echo "$base" | sed -n 's/^\([0-9]\{4\}\)-[a-z0-9-]*\.md$/\1/p')
  if [ -z "$num" ]; then
    error "decisiones/$base: el nombre debe ser NNNN-tema.md (cuatro cifras y minúsculas con guiones)"
    continue
  fi
  n=$((10#$num))
  [ "$n" -eq "$esperado" ] || aviso "decisiones: se esperaba el número $(printf %04d "$esperado") y aparece $num"
  esperado=$((n + 1))

  estado=$(estado_adr "$num")
  case "$estado" in
    propuesta | aceptada) ;;
    "sustituida por "[0-9][0-9][0-9][0-9])
      otro=${estado#sustituida por }
      ls "$plan"/decisiones/"$otro"-*.md >/dev/null 2>&1 || error "decisiones/$base: la sustituye $otro, que no existe"
      ;;
    *) error "decisiones/$base: falta '- Estado: …' o no es propuesta, aceptada ni 'sustituida por NNNN'" ;;
  esac
done

# ADRs enlazados desde el mapa o las rebanadas que no existen.
refs=$(grep -oh 'decisiones/[0-9]\{4\}-[a-z0-9-]*\.md' "$mapa" "$plan"/rebanadas/*.md 2>/dev/null | sort -u)
for ref in $refs; do
  [ -f "$plan/$ref" ] || error "se enlaza $ref, que no existe"
done

echo
if [ "$errores" -eq 0 ]; then
  echo "✓ plan/ correcto ($avisos avisos)"
else
  echo "$errores errores, $avisos avisos"
  exit 1
fi
