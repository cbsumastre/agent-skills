# Cómo contribuir

¡Gracias por tu interés! 🙌 Este repositorio es mi colección personal de [Agent Skills](https://agentskills.io), así que la última palabra sobre qué entra la tengo yo, pero las ideas, los avisos de errores y las mejoras son bienvenidos.

Al participar aceptas el [código de conducta](CODE_OF_CONDUCT.md).

## Qué puedes hacer

- ✅ **Usar los skills** en tus proyectos, personales o comerciales, y **modificarlos** a tu gusto: la [licencia MIT](LICENSE) lo permite. Solo te pide conservar el aviso de copyright y la licencia en las copias.
- ✅ **Hacer un fork** y mantener tu propia versión, o tomar un skill como base para los tuyos.
- ✅ **Abrir un _issue_** para avisar de un error, proponer una mejora o sugerir un skill nuevo.
- ✅ **Enviar un _pull request_** con correcciones o mejoras (lee antes las reglas de abajo).

## Qué no

- ❌ **Reportar vulnerabilidades en un _issue_ público.** Sigue la [política de seguridad](SECURITY.md).
- ❌ **Presentar un fork como el proyecto oficial** ni quitar el aviso de copyright y la licencia.
- ❌ **Abrir _pull requests_ grandes sin hablarlo antes.** Un skill nuevo o un cambio de diseño empiezan por un _issue_: así no pierdes tiempo en algo que no encaja.
- ❌ **Enviar contenido generado sin revisar.** Puedes usar agentes de IA para preparar tu aporte (el repo va de eso), pero tú eres responsable de haberlo leído, probado y entendido.
- ❌ **Incluir secretos, datos personales o código con una licencia incompatible con MIT.**

## Antes de empezar

- Mira si ya hay un [_issue_](../../issues) o [_pull request_](../../pulls) sobre lo mismo.
- Para cambios pequeños (una errata, una versión desactualizada, un error claro) puedes ir directamente al _pull request_.
- Para todo lo demás, abre primero un _issue_ y espera a que lo comentemos.

## Cómo preparar un _pull request_

1. Haz un fork y crea una rama desde `main`.
2. Abre el repo en VS Code con **"Dev Containers: Reopen in Container"**: el entorno tiene todo lo necesario (ver el [README](README.md#-desarrollar)).
3. Sigue las convenciones del repo, descritas en [`AGENTS.md`](AGENTS.md) (si trabajas con un agente de código, ya las lee él):
   - Todo en español: instrucciones, plantillas y comentarios.
   - Instrucciones neutras respecto al agente: "pregunta al usuario", no "usa la herramienta X".
   - Scripts en bash portable (también macOS con bash 3.2, sin `jq` ni Python).
   - Nada de versiones de memoria: se comprueban en la documentación oficial.
4. Si cambias un skill, sube su `metadata.version` en `SKILL.md`. Si añades uno, sigue [los pasos del README](README.md#-añadir-un-skill-nuevo).
5. Pruébalo como se explica en [Probar un skill](README.md#-probar-un-skill), idealmente con dos agentes distintos, y ejecuta:

   ```bash
   bash scripts/validar-skills.sh --forzar
   ```

6. Escribe los commits en [Conventional Commits](https://www.conventionalcommits.org/es/) en español: `fix(configurar-entorno-desarrollo): corrige la versión de Node`.
7. Abre el _pull request_ y rellena la plantilla.

## Qué pasa después

- El workflow valida los skills y construye los devcontainer de prueba. Tienen que pasar.
- Reviso todos los _pull requests_ yo mismo: ningún cambio entra en `main` sin mi aprobación. Es un proyecto personal, así que puedo tardar unos días en responder.
- Puedo pedirte cambios, hacerlos yo o cerrar el _pull request_ si no encaja con la dirección del repo. No es nada personal. 🙂
- Al aportar, aceptas que tu contribución se publique bajo la [licencia MIT](LICENSE) del repositorio.
