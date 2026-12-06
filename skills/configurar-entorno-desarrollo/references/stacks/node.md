# Node: APIs, CLIs, librerías y apps web sin framework

Cubre dos casos:

- **Node sin frontend**: APIs, CLIs y librerías.
- **Node con frontend sin framework**: un servidor Node que sirve HTML, CSS y JS sin framework ni build (prototipos, apps de prueba, apps que guardan los datos en `localStorage`). Si el usuario pide Vue, React u otro framework, usa su referencia en lugar de este caso.

## devcontainer

- Features: solo las comunes.
- Extensiones: `dbaeumer.vscode-eslint`, `esbenp.prettier-vscode`.
- post-create: `[ -f package.json ] && npm install || true`.

## Generar la aplicación (dentro del contenedor)

`npm init -y` y, si el usuario quiere TypeScript, `npm i -D typescript @types/node tsx` y `npx tsc --init`. Si pide un framework (Express, Fastify, NestJS…), usa su generador oficial.

Con frontend sin framework no hay generador. Después de `npm init -y`, deja los scripts preparados para que el agente cree `server.js` y `public/`:

```bash
npm pkg set type=module scripts.dev="node --watch server.js" scripts.start="node server.js" scripts.test="node --test"
```

Por defecto, el servidor usa el módulo nativo `node:http`, sin dependencias, porque para servir estáticos basta y no hay nada que mantener. Si el usuario pide Express o Fastify, usa el framework.

## AGENTS.md

- Comandos típicos: `npm run dev` (con `tsx watch` o `node --watch`), `npm test`, `npm run build`, `npm run lint`. Con frontend sin framework no hay build, y los tests van con el runner nativo `node --test`.
- Convenciones: módulos ES (`"type": "module"`), TypeScript estricto si se usa.
- Si la API sirve a una app web hecha en otro proyecto, la PWA es de ese frontend, no de este proyecto.
- Con frontend sin framework:
  - En la sección de estructura, propone `server.js` (sirve `public/` con el tipo MIME correcto y rechaza rutas fuera de esa carpeta), `public/` (el frontend) y `test/`.
  - Si los datos van en `localStorage`, añade a las convenciones que el acceso pasa por un único módulo, con versión del formato y migración de los datos guardados, y que va envuelto en `try/catch`: `localStorage` falla en modo privado o con la cuota llena, y la app debe seguir funcionando en memoria.

## IA

Si el proyecto usa IA (el cliente de un proveedor, LangChain.js…):

- **Ollama en el anfitrión:** `references/ollama.md` (conexión, configuración en Linux y cliente de Node).
- **Proveedores de pago** (OpenAI, Anthropic…): la clave llega del anfitrión por el compose (`OPENAI_API_KEY: ${OPENAI_API_KEY:-}`), nunca en el repo ni en un `.env` versionado.
- **Convenciones para AGENTS.md:** los prompts en archivos o constantes con nombre, no concatenados por el código; el cliente del modelo se crea en un solo módulo; los tests no llaman al modelo real (se sustituye por un doble).

## PWA (solo con frontend sin framework, si el usuario la quiere)

Solo si el usuario quiere PWA (preferencias del paso 2; por defecto, sí). Sin Vite no hay `vite-plugin-pwa`, así que se hace a mano. Añade este bloque a la sección PWA de AGENTS.md:

```markdown
La aplicación es una PWA. Al no usar Vite, se hace a mano:

- `public/manifest.webmanifest` con nombre, nombre corto, `start_url`, `display: "standalone"`, colores e iconos (192 y 512 px, y uno `maskable`). Se enlaza desde `index.html`.
- `public/sw.js`: service worker que precachea los archivos de `public/` y responde desde la caché cuando no hay red. Cambia el nombre de la caché (con una versión) cada vez que cambien los archivos, para que se actualice.
- El servidor debe servir `.webmanifest` como `application/manifest+json` y `sw.js` sin caché agresiva.
- Comprueba que es instalable y que funciona offline desde `http://localhost:<puerto>`.
- Cualquier página o recurso nuevo debe estar en la lista de precacheo del service worker.
```

## Permisos en .claude/settings.json

`"Bash(npm run *)"`, `"Bash(npm install *)"`, `"Bash(npm test *)"`, `"Bash(npx tsc *)"`.

## .gitignore

La base común (`references/devcontainer.md`) más: `node_modules/`, `dist/`, `coverage/`.
