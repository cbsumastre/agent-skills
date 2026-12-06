# Next.js (React full-stack)

## devcontainer

- Features: solo las comunes. Next.js pide Node 20.9 o superior.
- Extensiones: `dbaeumer.vscode-eslint`, `esbenp.prettier-vscode` y `bradlc.vscode-tailwindcss` (la configuración recomendada trae Tailwind).
- post-create: `[ -f package.json ] && npm install || true`.

## Generar la aplicación (dentro del contenedor)

`npx create-next-app@latest <nombre> --yes`. Con `--yes` usa la configuración recomendada: TypeScript, ESLint, Tailwind, App Router y Turbopack. Crea una carpeta nueva, así que genéralo en `/tmp` y copia sin pisar (regla común de `devcontainer.md`).

**Ojo:** create-next-app genera su propio `AGENTS.md`, con instrucciones para que los agentes usen la documentación de Next.js incluida en `node_modules`. Con `rsync --ignore-existing` se conserva el nuestro: copia su contenido a una sección "Next.js" del nuestro en lugar de perderlo.

## PWA (si el usuario la quiere)

Solo si el usuario quiere PWA (preferencias del paso 2; por defecto, sí). Si no, quita la sección PWA de AGENTS.md.

Según la guía oficial de Next.js. Bloque para la sección PWA de AGENTS.md:

```markdown
La aplicación es una PWA:
- Manifest en `app/manifest.ts` (API de metadatos del App Router), con iconos de 192 y 512 px en `public/`.
- Soporte offline con Serwist (la opción que propone la documentación de Next.js para cachear con service worker); comprobar en su documentación la integración actual para Turbopack.
- Comprobar la instalación y el modo offline con el build de producción (`npm run build && npm run start`), no con el servidor de desarrollo. Para probar notificaciones en local hace falta HTTPS (`next dev --experimental-https`).
```

## AGENTS.md

- **Comandos:** `npm run dev` (en `http://localhost:3000`), `npm run build`, `npm run start`, `npm run lint` y `npx next upgrade` para actualizar.
- **Convenciones:**
  - Server Components por defecto;
  - `'use client'` solo donde haga falta interactividad;
  - Server Actions para las mutaciones;
  - alias de imports `@/*`.

## Permisos en .claude/settings.json

`"Bash(npm run *)"`, `"Bash(npm install *)"`, `"Bash(npx tsc *)"`.

## .gitignore

El que genera create-next-app, combinado con la base común: `node_modules/`, `.next/`, `out/` y `next-env.d.ts`.
