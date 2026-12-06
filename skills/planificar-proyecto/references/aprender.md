# Aprender de cada ejecución

Este paso aplica cuando, durante la ejecución, el usuario corrigió algo, el skill se equivocó o le faltaba un caso. Sirve para convertir esa corrección en un cambio del skill y que la próxima vez salga bien a la primera. Ejemplos: una pregunta que sobraba o que faltaba, una sección de plantilla que nunca usa, otra forma de expresar el apetito, un paso que no encajaba.

## Qué cuenta como aprendizaje

- **Sí:** correcciones que se repetirían en otros proyectos. Por ejemplo: "no quiero ADRs para elegir librerías pequeñas", "el apetito siempre en sesiones", "pregúntame antes el público objetivo".
- **No:** decisiones propias de este proyecto, como una actividad del mapa o una decisión concreta. Tampoco gustos que el usuario no ha pedido conservar.
- **Si dudas:** pregunta "¿esto lo quieres siempre o solo en este proyecto?".

## Cómo proponerlo

1. Resume en una o dos líneas cada aprendizaje y el archivo del skill donde iría:
   - `SKILL.md`: pasos y preguntas;
   - `references/…`: criterios de mapa, decisiones y rebanadas;
   - `assets/…`: plantillas. Si cambia el formato de `plan/`, avisa de que `implementar-plan` también lo lee y habría que adaptarlo.
2. Muestra el cambio exacto (antes y después) y pregunta si lo aplicas.
3. Respeta las convenciones de quien mantiene el skill:
   - todo en español;
   - explicar el porqué en lugar de dar órdenes;
   - nada de versiones ni configuraciones escritas de memoria: compruébalas en la documentación oficial.

## Dónde aplicarlo

Comprueba qué es la carpeta del skill (la que contiene este archivo):

- **Es un checkout de git** (`git -C <carpeta> rev-parse --show-toplevel` funciona, aunque se llegue por un symlink): aplica el cambio ahí, tras la confirmación del usuario. No hagas commit, que lo hace el usuario, y dile qué archivos has cambiado.
- **Es una copia instalada** (por ejemplo, con `npx skills add`): **no la edites**, porque `npx skills update` la sobrescribiría y el cambio se perdería. Muestra el parche (diff unificado con rutas relativas a la carpeta del skill) para aplicarlo en el repositorio del skill (`cbsumastre/agent-skills`) y recuerda después `npx skills update planificar-proyecto -g`.
