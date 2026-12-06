# Vue o React con Vite

## devcontainer

- Features: solo las comunes (la base ya trae Node, en su versión LTS).
- Extensiones: `dbaeumer.vscode-eslint`, `esbenp.prettier-vscode`. Para Vue, además `Vue.volar`.
- Montajes y variables: ninguno salvo servicios.
- post-create: `[ -f package.json ] && npm install || true`.

VS Code reenvía el puerto del servidor de Vite (5173) al detectarlo: se abre en el navegador del anfitrión en `http://localhost:5173`.

## Generar la aplicación (siguientes pasos, dentro del contenedor)

La carpeta ya tiene archivos, así que el asistente preguntará qué hacer con ellos. Hay que elegir **ignorarlos y continuar** ("Ignore files and continue"); nunca "Remove existing files", que borraría `.devcontainer/`, AGENTS.md y el resto de lo generado por este skill. El asistente escribe su propio `.gitignore` encima del nuestro: combínalos después (paso 7 de SKILL.md). Si algo falla, usa la regla común de `devcontainer.md`: generar en `/tmp` y copiar sin pisar.

Para una app de escritorio (Tauri), este frontend va **sin** el bloque PWA.

- Vue: `npm create vue@latest .` (asistente oficial, permite TypeScript, router, Pinia, Vitest…).
- React: `npm create vite@latest . -- --template react-ts`.

## PWA (si el usuario la quiere)

Solo si el usuario quiere PWA (preferencias del paso 2; por defecto, sí). Añade este bloque a la sección PWA de AGENTS.md, adaptando el framework:

```markdown
La aplicación es una PWA. Se usa `vite-plugin-pwa`:
- Plugin `VitePWA` en `vite.config` con `registerType: 'autoUpdate'` y el manifest (nombre, nombre corto, colores, iconos).
- Iconos generados con `@vite-pwa/assets-generator` a partir de un único SVG o PNG.
- Comprobar que es instalable y que funciona offline con el build de producción (`npm run build && npm run preview`), no con el servidor de desarrollo.
- Cualquier página o recurso nuevo debe funcionar con el service worker (cuidado con rutas y caché).
```

Si el proyecto ya está generado, ofrece instalar y configurar `vite-plugin-pwa`; si no, déjalo como siguiente paso.

## AGENTS.md

- Comandos: `npm run dev`, `npm run build`, `npm run preview`, `npm run test` (si hay Vitest), `npm run lint`.
- Convenciones Vue: Composition API con `<script setup lang="ts">`. React: componentes funcionales y hooks, TypeScript.

## Permisos en .claude/settings.json

`"Bash(npm run *)"`, `"Bash(npm install *)"`, `"Bash(npx vitest *)"`, `"Bash(npx tsc *)"`.

## .gitignore

La base común (`references/devcontainer.md`) más: `node_modules/`, `dist/`, `dev-dist/` (lo genera vite-plugin-pwa en desarrollo).
