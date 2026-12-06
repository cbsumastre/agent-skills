# React Native con Expo

## devcontainer

- Features: solo las comunes.
- Extensiones: `expo.vscode-expo-tools`, `dbaeumer.vscode-eslint`, `esbenp.prettier-vscode`.
- post-create: `[ -f package.json ] && npm install || true` y la instalación de `@expo/ngrok` (ver "Probar en el móvil").

## Probar en el móvil

El móvil no ve el contenedor: Metro (puerto 8081) escucha dentro de la red de Docker, y el reenvío de puertos de VS Code solo llega al anfitrión, no a la red Wi-Fi. Por eso, para Expo Go o un development build, Metro se arranca con túnel: `npx expo start --tunnel`. El túnel necesita el paquete `@expo/ngrok`, que se instala en post-create (documentación de Expo CLI, comprobada el 2026-11-12):

```bash
echo "==> Túnel de Expo (el móvil no ve el contenedor)"
npm install -g @expo/ngrok || true
```

Para la versión web (`npx expo start --web`), basta con el reenvío de puertos de VS Code: se abre en el navegador del anfitrión.

Los emuladores Android/iOS no corren dentro del contenedor: se usan en el anfitrión o en un móvil real.

Cómo prueba el usuario (Expo Go, development build, web) se pregunta en el paso 2 de SKILL.md; guárdalo en la sección de comandos de AGENTS.md.

## Generar la aplicación (dentro del contenedor)

`npx create-expo-app@latest .`. Si se niega porque la carpeta no está vacía, sigue la regla común de `devcontainer.md`: generar en `/tmp` y copiar sin pisar.

## AGENTS.md

- Comandos: `npx expo start --tunnel` (móvil; sin túnel el móvil no ve el contenedor), `npx expo start --web`, `npm run lint`, `npx expo install <paquete>` para añadir dependencias (elige versiones compatibles con el SDK, a diferencia de `npm install`).
- Convenciones: Expo Router para la navegación, TypeScript, componentes funcionales.
- Si también se publica la versión web y el usuario quiere PWA (preferencias del paso 2), aplica el bloque PWA adaptado a Expo (manifest en `app.json` → `web`).

## Permisos en .claude/settings.json

`"Bash(npm run *)"`, `"Bash(npx expo install *)"`, `"Bash(npx tsc *)"`. No preapruebes `npx expo start`: se queda corriendo y es mejor lanzarlo a mano.

## .gitignore

La base común (`references/devcontainer.md`) más lo que genere create-expo-app (`node_modules/`, `.expo/`, `dist/`…). Combínalos sin duplicar.
