# Política de seguridad

Los skills de este repositorio generan configuración que acaba ejecutándose en tu máquina: devcontainers, scripts de instalación, MCPs y servicios. Por eso me tomo en serio cualquier fallo de seguridad.

## Versiones con soporte

Solo se corrige la **última versión publicada de cada skill** (ver las [releases](../../releases)). Si usas una versión anterior, actualiza antes de reportar: puede que ya esté corregido.

## Cómo reportar una vulnerabilidad

**No abras un _issue_ público.** Repórtala de forma privada con el [aviso privado de vulnerabilidades de GitHub](../../security/advisories/new) (pestaña **Security** → **Report a vulnerability**).

Incluye, si puedes:

- El skill y la versión afectados.
- Qué puede pasar (por ejemplo, un script que ejecuta código no esperado o un devcontainer que expone un puerto o un secreto).
- Los pasos para reproducirlo.

## Qué esperar

- Es un proyecto personal mantenido por una sola persona: intentaré responder en una semana.
- Te mantendré al tanto de si lo confirmo, cómo lo corrijo y cuándo se publica la versión corregida.
- Si quieres, te mencionaré en el aviso de seguridad cuando se publique.

## Qué entra y qué no

Entra cualquier fallo en el contenido de este repositorio: instrucciones de un skill que lleven al agente a hacer algo inseguro, plantillas, scripts y workflows.

No entran los fallos de las herramientas externas que usan los skills (Claude Code, opencode, Docker, las imágenes base, los MCPs…): repórtalos a sus responsables. Si un skill instala una versión vulnerable de una de ellas, eso sí se puede reportar aquí.
