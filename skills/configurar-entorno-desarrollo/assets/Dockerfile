# Imagen base mínima. Todo lo demás lo añaden las features de devcontainer.json:
#   common-utils → usuario vscode, sudo, git, curl…
#   node, github-cli, claude-code (y las del stack: java…)
# El propio Dockerfile añade la zona horaria y opencode v2.
FROM debian:bookworm-slim

# Zona horaria: tzdata no viene en la imagen slim, así que se instala y se fija la elegida
# (Europe/Madrid salvo que el usuario haya pedido otra).
# curl y ca-certificates tampoco vienen: hacen falta para descargar el instalador de opencode.
# jq se instala explícitamente: es útil en scripts para leer JSON y no conviene depender
# de que lo traiga alguna feature.
# python3 completo: alguna feature deja solo python3-minimal, que no trae la biblioteca estándar
# (falla hasta "import json"). Así cualquier script o herramienta con Python funciona.
# libatomic1: los binarios oficiales de Node 26 enlazan con libatomic.so.1 (los de la 24 no), que no
# viene en la imagen slim ni la instala la feature de Node. Sin ella "node" no arranca y la
# feature aborta el build ("error while loading shared libraries: libatomic.so.1").
# Va aquí porque el Dockerfile se construye antes que las features.
ENV TZ={{ZONA_HORARIA}}
RUN apt-get update \
    && apt-get install -y --no-install-recommends tzdata curl ca-certificates jq python3 libatomic1 \
    && ln -snf /usr/share/zoneinfo/$TZ /etc/localtime \
    && echo $TZ > /etc/timezone \
    && rm -rf /var/lib/apt/lists/*

# {{DOCKERFILE_DEL_STACK}}

# opencode v2 (asistente de código alternativo). El instalador v2 instala en $HOME/.opencode/bin;
# se usa un HOME temporal y se mueve el binario a /usr/local/bin para que lo vea cualquier usuario.
# Versión fijada para builds reproducibles (la última al generar el proyecto, de scripts/versiones.sh):
# para actualizar, cambia el ARG y reconstruye.
# (https://opencode.ai/install instala la v1; la v2 tiene su propio instalador.)
ARG OPENCODE_VERSION={{VERSION_OPENCODE}}
RUN curl -fsSL https://opencode.ai/v2/install -o /tmp/opencode-install \
    && HOME=/tmp/opencode-home bash /tmp/opencode-install --version "$OPENCODE_VERSION" --no-modify-path \
    && mv /tmp/opencode-home/.opencode/bin/opencode /usr/local/bin/opencode \
    && rm -rf /tmp/opencode-install /tmp/opencode-home \
    && opencode --version
