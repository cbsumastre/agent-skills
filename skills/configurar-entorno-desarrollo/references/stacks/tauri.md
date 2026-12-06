# Tauri (aplicaciones de escritorio)

Frontend web (Vue, React…) y backend en Rust, empaquetados como aplicación de escritorio. Combínalo con la referencia del frontend (`web-vite.md` normalmente), pero **sin el bloque PWA**: es una app de escritorio.

## Límites del contenedor (díselos al usuario en el resumen)

- **Ventana de la aplicación.** La ventana de `npm run tauri dev` se muestra en el escritorio del anfitrión reenviando X11 (sección siguiente). Funciona con anfitrión Linux, tanto con X11 como con Wayland a través de XWayland. Está **pendiente de probar**. En macOS y Windows no hay servidor X por defecto: allí la interfaz se desarrolla en el navegador con el servidor del frontend.
- **Compilación.** Dentro del contenedor solo se compila para Linux. Los instaladores de Windows y macOS se generan en esos sistemas o en CI.

## Reenvío de X11 (ventana en el escritorio del anfitrión)

El contenedor usa el servidor X del anfitrión a través de su socket. El acceso se concede solo al usuario local con `xhost +SI:localuser:<usuario>`, no a cualquiera con `xhost +`. Funciona porque, en Linux, Dev Containers ajusta el UID de `vscode` al del usuario del anfitrión, así que el servidor X lo reconoce como el mismo usuario.

- **Montaje** (en `volumes:` del servicio `dev` del compose, `{{MONTAJES_DEL_STACK}}`): el socket de X del anfitrión.

  ```yaml
  # Socket del servidor X del anfitrión: la ventana de Tauri se dibuja en su escritorio
  - /tmp/.X11-unix:/tmp/.X11-unix
  ```

- **`initializeCommand`** (en `devcontainer.json`; si ya existe por otra caché, añádelo al final separado con `;`):

  ```bash
  mkdir -p /tmp/.X11-unix; command -v xhost >/dev/null 2>&1 && xhost +SI:localuser:"$(id -un)" >/dev/null 2>&1 || true
  ```

  - `mkdir -p` deja que el montaje funcione también en anfitriones sin servidor X, como macOS, donde la carpeta no existe.
  - `xhost` concede el acceso en cada arranque, porque el permiso dura lo que la sesión gráfica del anfitrión.
- **Variables** (en `environment` del servicio `dev` del compose, `{{VARIABLES}}`):

  ```yaml
  # Pantalla del anfitrión (vacía si no tiene servidor X)
  DISPLAY: ${DISPLAY:-}
  # GTK por X11: en escritorios Wayland usa XWayland, que es lo que llega por el socket
  GDK_BACKEND: x11
  # Evita la ventana en blanco de WebKitGTK (solución de la documentación de Tauri para gráficos en Linux)
  WEBKIT_DISABLE_DMABUF_RENDERER: "1"
  ```

- **Aceleración gráfica (opcional)**: solo con anfitrión Linux y si el usuario la pide, añade al servicio `dev` del compose `devices: ["/dev/dri:/dev/dri"]`. Sin ella, WebKitGTK dibuja por software, lo que basta para desarrollar.

Para comprobarlo dentro del contenedor: `echo $DISPLAY` no debe salir vacío, y `npm run tauri dev` debe abrir la ventana en el escritorio del anfitrión.

## devcontainer

- Features (antes de node en `features` y en `overrideFeatureInstallOrder`):

  ```jsonc
  "ghcr.io/devcontainers/features/rust:1": {},
  ```

  Y en el orden: `"ghcr.io/devcontainers/features/rust"` entre common-utils y node.
- Paquetes de sistema que pide Tauri v2 en Debian (documentación oficial de prerrequisitos). Van en `{{DOCKERFILE_DEL_STACK}}`:

  ```dockerfile
  # Dependencias de sistema de Tauri v2 (WebKitGTK, bandeja del sistema, SVG…).
  # fonts-dejavu-core: la imagen slim no trae fuentes y la ventana mostraría el texto como cuadros.
  RUN apt-get update \
      && apt-get install -y --no-install-recommends libwebkit2gtk-4.1-dev build-essential wget file \
         libxdo-dev libssl-dev libayatana-appindicator3-dev librsvg2-dev fonts-dejavu-core \
      && rm -rf /var/lib/apt/lists/*
  ```

- Extensiones: `tauri-apps.tauri-vscode`, `rust-lang.rust-analyzer`, más las del frontend.
- post-create: `[ -f package.json ] && npm install || true`.

## Generar la aplicación (dentro del contenedor)

`npm create tauri-app@latest`. Es un asistente interactivo que crea una carpeta nueva: genéralo en `/tmp` y copia sin pisar (regla común de `devcontainer.md`).

## AGENTS.md

- **Comandos:**
  - `npm run tauri dev` (la ventana sale en el escritorio del anfitrión Linux por X11);
  - `npm run dev` (solo el frontend, en el navegador);
  - `npm run tauri build` (para Linux, dentro del contenedor);
  - `cargo test` y `cargo clippy`, dentro de `src-tauri/`.
- **Convenciones:** la lógica con acceso al sistema va en comandos de Rust (`#[tauri::command]`), no en el frontend. Los permisos de la app se declaran en las capabilities de `src-tauri/`.

## Permisos en .claude/settings.json

`"Bash(npm run *)"`, `"Bash(cargo test *)"`, `"Bash(cargo clippy *)"`, `"Bash(cargo check *)"`.

## .gitignore

La base común, lo del frontend y `src-tauri/target/`.
