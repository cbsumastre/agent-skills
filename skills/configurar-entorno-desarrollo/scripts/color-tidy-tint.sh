#!/usr/bin/env bash
# Genera el .vscode/settings.json con el color de Tidy Tint (extensión cbsumastre-es.tidy-tint).
#
# Por qué no basta con escribir "tidyTint.color": la extensión no lo aplica al arrancar. Solo lo
# escribe cuando el usuario elige un color, y entonces escribe también 13 claves de
# workbench.colorCustomizations derivadas de ese color. Este script reproduce ese cálculo
# (src/palette.ts y src/colors.ts del repo github.com/cbsumastre/tidy-tint) para que el proyecto se
# abra ya tintado, exactamente como si el usuario hubiera usado "Tidy Tint: Change Color".
#
# Provisional: cuando la extensión aplique tidyTint.color al arrancar (generando ella las claves
# derivadas), bastará con escribir esa clave y este script se podrá borrar. Hasta entonces, si cambia
# el cálculo de la extensión (palette.ts, colors.ts), hay que replicarlo aquí.
#
# Se ejecuta en el anfitrión, que puede ser macOS: solo bash y awk (awk tiene coma flotante y ^).
#
# Uso: bash scripts/color-tidy-tint.sh [#rrggbb | #rgb | favorito | aleatorio]
#   favorito: uno de la paleta por defecto de la extensión (sin distinguir mayúsculas; los espacios
#   pueden ir como guiones): tomato-red, orange, yellow, green, teal, blue, purple, pink.
#   Sin argumento, aleatorio.
# Salida: el JSON completo por stdout. Si el argumento no es válido, error y código 1.
set -euo pipefail

arg="${1:-aleatorio}"
norm=$(printf '%s' "$arg" | tr '[:upper:]' '[:lower:]' | tr ' _' '--')

# Paleta de favoritos por defecto (tidyTint.favoriteColors en el package.json de la extensión).
case "$norm" in
  tomato-red|tomato|red|rojo) hex="d63c3c" ;;
  orange|naranja)             hex="e8772e" ;;
  yellow|amarillo)            hex="f2c94c" ;;
  green|verde)                hex="2e8b57" ;;
  teal|turquesa)              hex="1a9e9e" ;;
  blue|azul)                  hex="2f6fd6" ;;
  purple|morado|violeta)      hex="7b4bc4" ;;
  pink|rosa)                  hex="c4417f" ;;
  aleatorio|random|"")        hex="" ;;
  *)
    hex="${norm#\#}"
    # #rgb → #rrggbb, como parseHex de la extensión
    if printf '%s' "$hex" | grep -Eq '^[0-9a-f]{3}$'; then
      hex=$(printf '%s' "$hex" | sed 's/\(.\)/\1\1/g')
    fi
    if ! printf '%s' "$hex" | grep -Eq '^[0-9a-f]{6}$'; then
      echo "Color no válido: '$arg'. Usa #rrggbb, #rgb, un favorito (tomato-red, orange, yellow, green, teal, blue, purple, pink) o 'aleatorio'." >&2
      exit 1
    fi
    ;;
esac

if [ -n "$hex" ]; then
  r=$((16#${hex:0:2})); g=$((16#${hex:2:2})); b=$((16#${hex:4:2}))
else
  r=-1; g=-1; b=-1   # awk genera el color aleatorio
fi

# Semilla: $RANDOM de bash (distinto en cada ejecución) mezclado con la hora, acotado a 31 bits
# porque algunas awk (mawk) ignoran o truncan semillas mayores y repetirían siempre el mismo color.
seed=$(( ((RANDOM << 15) | RANDOM) ^ ($(date +%s) & 0x7fffffff) ))
awk -v r="$r" -v g="$g" -v b="$b" -v seed="$seed" '
function clamp(v) { return v < 0 ? 0 : (v > 255 ? 255 : v) }
function round(v) { return int(v + 0.5) }   # Math.round para valores no negativos
function h2(v) { return sprintf("%02x", round(clamp(v))) }
# toHex(c) y toHex(c, alpha): el alfa también se escribe en hex (0.6 → 99)
function hex(c) { return "#" h2(c["r"]) h2(c["g"]) h2(c["b"]) }
function hexa(c, a) { return hex(c) h2(a * 255) }
function lin(v) { v /= 255; return v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) ^ 2.4 }
function lum(c) { return 0.2126 * lin(c["r"]) + 0.7152 * lin(c["g"]) + 0.0722 * lin(c["b"]) }
function islight(c) { return lum(c) > 0.4 }
function setc(c, R, G, B) { c["r"] = R; c["g"] = G; c["b"] = B }
function mix(a, out, R, G, B, t) { setc(out, a["r"] + (R - a["r"]) * t, a["g"] + (G - a["g"]) * t, a["b"] + (B - a["b"]) * t) }
function readable(bg, out) { if (islight(bg)) setc(out, 21, 32, 43); else setc(out, 231, 231, 231) }
function max3(x, y, z) { return x > y ? (x > z ? x : z) : (y > z ? y : z) }
function min3(x, y, z) { return x < y ? (x < z ? x : z) : (y < z ? y : z) }
function min2(x, y) { return x < y ? x : y }
function fmod(x, m) { return x - m * int(x / m) }
function hsl2rgb(h, s, l, out,   a) {
  a = s * min2(l, 1 - l)
  setc(out, hf(0, h, l, a), hf(8, h, l, a), hf(4, h, l, a))
}
function hf(n, h, l, a,   k, m) {
  k = fmod(n + h / 30, 12)
  m = min3(k - 3, 9 - k, 1); if (m < -1) m = -1
  return 255 * (l - a * m)
}
# rotateHue(c, deg): a HSL, suma grados y vuelve a RGB
function rotate(c, deg, out,   R, G, B, mx, mn, l, d, s, h) {
  R = c["r"] / 255; G = c["g"] / 255; B = c["b"] / 255
  mx = max3(R, G, B); mn = min3(R, G, B); l = (mx + mn) / 2
  if (mx == mn) { h = 0; s = 0 }
  else {
    d = mx - mn
    s = l > 0.5 ? d / (2 - mx - mn) : d / (mx + mn)
    if (mx == R) h = (G - B) / d + (G < B ? 6 : 0)
    else if (mx == G) h = (B - R) / d + 2
    else h = (R - G) / d + 4
    h *= 60
  }
  hsl2rgb(fmod(h + deg + 360, 360), s, l, out)
}
BEGIN {
  if (r < 0) { srand(seed); hsl2rgb(rand() * 360, 0.55 + rand() * 0.25, 0.35 + rand() * 0.15, base) }
  else setc(base, r, g, b)

  readable(base, fg)
  rotate(base, 150, badge); readable(badge, badgefg)
  if (islight(base)) mix(base, hover, 0, 0, 0, 0.1); else mix(base, hover, 255, 255, 255, 0.1)

  # Mismo orden de claves que MANAGED_KEYS en src/palette.ts
  print "{"
  print "  \"workbench.colorCustomizations\": {"
  printf "    \"activityBar.background\": \"%s\",\n", hex(base)
  printf "    \"activityBar.activeBackground\": \"%s\",\n", hex(base)
  printf "    \"activityBar.foreground\": \"%s\",\n", hex(fg)
  printf "    \"activityBar.inactiveForeground\": \"%s\",\n", hexa(fg, 0.6)
  printf "    \"activityBarBadge.background\": \"%s\",\n", hex(badge)
  printf "    \"activityBarBadge.foreground\": \"%s\",\n", hex(badgefg)
  printf "    \"titleBar.activeBackground\": \"%s\",\n", hex(base)
  printf "    \"titleBar.activeForeground\": \"%s\",\n", hex(fg)
  printf "    \"titleBar.inactiveBackground\": \"%s\",\n", hexa(base, 0.6)
  printf "    \"titleBar.inactiveForeground\": \"%s\",\n", hexa(fg, 0.6)
  printf "    \"statusBar.background\": \"%s\",\n", hex(base)
  printf "    \"statusBar.foreground\": \"%s\",\n", hex(fg)
  printf "    \"statusBarItem.hoverBackground\": \"%s\"\n", hex(hover)
  print "  },"
  printf "  \"tidyTint.color\": \"%s\"\n", hex(base)
  print "}"
}'
