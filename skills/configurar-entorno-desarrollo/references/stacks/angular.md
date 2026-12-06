# Angular

## devcontainer

- Features: solo las comunes.
- Extensiones: `Angular.ng-template`, `dbaeumer.vscode-eslint`, `esbenp.prettier-vscode`.
- post-create: `[ -f package.json ] && npm install || true`.

## Generar la aplicación (dentro del contenedor)

`npx @angular/cli@latest new <nombre>`. `ng new` crea una carpeta nueva y se tiene que ejecutar fuera de cualquier workspace de Angular: genéralo en `/tmp` y copia sin pisar (regla común de `devcontainer.md`). Si no hay `@angular/cli` global, `npx` evita tener que instalarlo.

## PWA (si el usuario la quiere)

Solo si el usuario quiere PWA (preferencias del paso 2; por defecto, sí). Si no, quita la sección PWA de AGENTS.md.

Con el soporte oficial de service worker de Angular. Bloque para la sección PWA de AGENTS.md:

```markdown
La aplicación es una PWA, añadida con `ng add @angular/pwa`. Instala `@angular/service-worker` y crea `ngsw-config.json` (estrategias de caché) y `manifest.webmanifest`. Comprobar la instalación y el modo offline con el build de producción: `ng build` y `npx http-server -p 8080 -c-1 dist/<proyecto>/browser` (o `ng serve --configuration=production`), no con `ng serve` normal.
```

Si el proyecto ya está generado, ofrece ejecutar `ng add @angular/pwa`; si no, déjalo como siguiente paso.

## AGENTS.md

- **Comandos:** `npx ng serve` (en `http://localhost:4200`), `npx ng build`, `npx ng test`, `npx ng lint` (si está configurado) y `npx ng generate <tipo> <nombre>` para crear componentes y servicios.
- **Convenciones:**
  - componentes standalone;
  - signals para el estado;
  - control de flujo nuevo en plantillas (`@if`, `@for`);
  - inyección con `inject()`.

## Permisos en .claude/settings.json

`"Bash(npm run *)"`, `"Bash(npx ng *)"`, `"Bash(npm install *)"`.

## .gitignore

El que genera `ng new`, combinado con la base común: `node_modules/`, `dist/`, `.angular/`.
