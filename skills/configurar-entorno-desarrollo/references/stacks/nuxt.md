# Nuxt (Vue full-stack)

Vue con renderizado en servidor, rutas por archivos y API en el mismo proyecto.

## devcontainer

- Features: solo las comunes. Nuxt pide Node 22 o superior, y la base usa la LTS actual.
- Extensiones: `Vue.volar`, `dbaeumer.vscode-eslint`, `esbenp.prettier-vscode`.
- post-create: `[ -f package.json ] && npm install || true`.

## Generar la aplicación (dentro del contenedor)

`npm create nuxt@latest <nombre>` crea una carpeta nueva: genéralo en `/tmp` y copia sin pisar (regla común de `devcontainer.md`).

## PWA (si el usuario la quiere)

Solo si el usuario quiere PWA (preferencias del paso 2; por defecto, sí). Si no, quita la sección PWA de AGENTS.md.

Con la integración de vite-plugin-pwa para Nuxt (`npx nuxi@latest module add @vite-pwa/nuxt`). Bloque para la sección PWA de AGENTS.md:

```markdown
La aplicación es una PWA, con el módulo `@vite-pwa/nuxt` (en `modules` de `nuxt.config`; opciones bajo la clave `pwa`: manifest con nombre, nombre corto, colores e iconos, y `registerType: 'autoUpdate'`). Comprobar la instalación y el modo offline con el build de producción (`npm run build && npm run preview`), no con el servidor de desarrollo.
```

Si el proyecto ya está generado, ofrece instalar el módulo; si no, déjalo como siguiente paso.

## AGENTS.md

- **Comandos:** `npm run dev` (en `http://localhost:3000`), `npm run build`, `npm run preview`, `npm run lint` (si existe) y `npx nuxi typecheck`.
- **Convenciones:**
  - Composition API con `<script setup lang="ts">`;
  - datos con `useFetch` y `useAsyncData`;
  - API en `server/api/`.

## Permisos en .claude/settings.json

`"Bash(npm run *)"`, `"Bash(npm install *)"`, `"Bash(npx nuxi *)"`.

## .gitignore

La base común más: `node_modules/`, `.nuxt/`, `.output/`, `.data/`, `dist/`.
