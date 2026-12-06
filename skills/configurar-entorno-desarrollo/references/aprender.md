# Aprender de cada ejecución

Si durante la ejecución el usuario corrigió algo, el skill se equivocó o le faltaba un caso. Este paso convierte esa corrección en un cambio del skill, para que la próxima vez salga bien a la primera. Ejemplos: otro valor por defecto, un archivo que faltaba, una extensión que quería, un paso que falló.

## Qué cuenta como aprendizaje

- **Sí:** correcciones que se repetirían en otros proyectos. Por ejemplo: "siempre quiero la extensión X", "este generador ya no acepta ese flag", "el puerto por defecto es otro".
- **No:** decisiones propias de este proyecto, como un nombre o una descripción concretos. Tampoco gustos que el usuario no ha pedido conservar.
- **Si dudas:** pregunta "¿esto lo quieres siempre o solo en este proyecto?".

## Cómo proponerlo

1. Resume en una o dos líneas cada aprendizaje y en qué archivo del skill iría:
   - `SKILL.md`: preguntas y pasos;
   - `references/…`: reglas, stacks y agentes;
   - `assets/…`: plantillas.
2. Muestra el cambio exacto (antes y después) y pregunta si lo aplicas.
3. Respeta las convenciones de quien mantiene el skill:
   - todo en español;
   - explicar el porqué en vez de dar órdenes;
   - nada de versiones ni configuraciones escritas de memoria: compruébalas en la documentación oficial.

## Dónde aplicarlo

Mira qué es la carpeta del skill (la que contiene este archivo):

- **Es un checkout de git** (`git -C <carpeta> rev-parse --show-toplevel` funciona, aunque se llegue por un symlink): aplica el cambio ahí, tras la confirmación del usuario. No hagas commit: lo hace el usuario. Dile qué archivos has cambiado.
- **Es una copia instalada** (por ejemplo, con `npx skills add`): **no la edites**, porque `npx skills update` la sobrescribiría y el cambio se perdería. Muestra el parche (diff unificado con rutas relativas a la carpeta del skill) para aplicarlo en el repo del skill (`cbsumastre/agent-skills`), y recuerda luego `npx skills update configurar-entorno-desarrollo -g`.
