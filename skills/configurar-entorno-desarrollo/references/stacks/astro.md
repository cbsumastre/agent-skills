# Astro

Webs de contenido, landings y blogs muy rápidos. Admite componentes de Vue, React y otros frameworks donde haga falta interactividad.

## devcontainer

- Features: solo las comunes.
- Extensiones: `astro-build.astro-vscode`, `esbenp.prettier-vscode`. Si usa componentes de Vue, añade también `Vue.volar`.
- post-create: `[ -f package.json ] && npm install || true`.

## Generar la aplicación (dentro del contenedor)

`npm create astro@latest`. El asistente pregunta dónde crear el proyecto: indica una carpeta nueva en `/tmp` y copia sin pisar (regla común de `devcontainer.md`).

## PWA (si el usuario la quiere)

Solo si el usuario quiere PWA (preferencias del paso 2; por defecto, sí). Si no, quita la sección PWA de AGENTS.md.

Con la integración de vite-plugin-pwa para Astro (`npm install -D @vite-pwa/astro`). Bloque para la sección PWA de AGENTS.md:

```markdown
La aplicación es una PWA, con `@vite-pwa/astro`: `AstroPWA({...})` en `integrations` de `astro.config`, con el manifest (nombre, nombre corto, colores, iconos) y `registerType: 'autoUpdate'`. Comprobar la instalación y el modo offline con el build de producción (`npm run build && npm run preview`), no con el servidor de desarrollo.
```

## AGENTS.md

- **Comandos:** `npm run dev`, `npm run build`, `npm run preview` y `npx astro check`.
- **Convenciones:**
  - HTML estático por defecto;
  - islas interactivas (`client:*`) solo donde hagan falta;
  - contenido en colecciones (`src/content/`) con esquema.

## Permisos en .claude/settings.json

`"Bash(npm run *)"`, `"Bash(npm install *)"`, `"Bash(npx astro *)"`.

## .gitignore

La base común más: `node_modules/`, `dist/`, `.astro/`.
