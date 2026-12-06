# Aprender de cada ejecución

Este paso aplica cuando, durante la ejecución, el usuario corrigió algo, el skill se equivocó o le faltaba un caso. Sirve para convertir esa corrección en un cambio del skill y que la próxima vez salga bien a la primera. Ejemplos: un resumen de tarea demasiado largo, un formato de commit que no quería, una verificación que siempre olvida, un tipo de desviación que no estaba previsto.

## Qué cuenta como aprendizaje

- **Sí:** correcciones que se repetirían en otros proyectos. Por ejemplo: "ejecuta siempre el lint antes de darla por hecha", "no me propongas el `git add`, solo el mensaje", "para también si cambias una dependencia".
- **No:** detalles propios de este proyecto, como un comando concreto (eso va en su `AGENTS.md`) o una decisión de diseño (eso va en un ADR). Tampoco gustos que el usuario no ha pedido conservar.
- **Si dudas:** pregunta "¿esto lo quieres siempre o solo en este proyecto?".

## Cómo proponerlo

1. Resume en una o dos líneas cada aprendizaje y el archivo del skill donde iría:
   - `SKILL.md`: pasos, paradas y resumen de cada tarea;
   - `references/desviaciones.md`: cómo actuar cuando el plan no encaja;
   - `references/formato-plan.md`: solo si cambia el formato de `plan/`, y entonces también hay que cambiar el skill `planificar-proyecto`, que es quien lo define.
2. Muestra el cambio exacto (antes y después) y pregunta si lo aplicas.
3. Respeta las convenciones de quien mantiene el skill:
   - todo en español;
   - explicar el porqué en lugar de dar órdenes;
   - nada de versiones ni configuraciones escritas de memoria: compruébalas en la documentación oficial.

## Dónde aplicarlo

Comprueba qué es la carpeta del skill (la que contiene este archivo):

- **Es un checkout de git** (`git -C <carpeta> rev-parse --show-toplevel` funciona, aunque se llegue por un symlink): aplica el cambio ahí, tras la confirmación del usuario. No hagas commit, que lo hace el usuario, y dile qué archivos has cambiado.
- **Es una copia instalada** (por ejemplo, con `npx skills add`): **no la edites**, porque `npx skills update` la sobrescribiría y el cambio se perdería. Muestra el parche (diff unificado con rutas relativas a la carpeta del skill) para aplicarlo en el repositorio del skill (`cbsumastre/agent-skills`) y recuerda después `npx skills update implementar-plan -g`.
