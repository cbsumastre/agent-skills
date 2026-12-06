---
name: planificar-proyecto
description: Decide con el usuario cómo abordar una aplicación o una funcionalidad y lo deja por escrito en la carpeta plan/ del proyecto - mapa de historias, esqueleto andante, rebanadas verticales en orden, decisiones técnicas como ADRs y, para la siguiente rebanada, un pitch con apetito, riesgos, lo que queda fuera y sus tareas. También replanifica con lo aprendido al terminar una rebanada. Úsalo cuando el usuario quiera pensar antes de programar, aunque no lo nombre - "¿cómo abordamos esta app?", "planifica el proyecto", "¿por dónde empiezo?", "quiero añadir pagos, piénsalo antes", "¿usamos Postgres o SQLite?", "prepara la siguiente rebanada", "replanifica". No lo uses para montar el entorno o el devcontainer, para escribir o cambiar código (eso es implementar-plan), commits ni dudas generales que no sean de un proyecto concreto.
license: MIT
compatibility: Cualquier agente compatible con Agent Skills. El script de comprobación necesita bash (Linux, macOS o WSL).
metadata:
  author: cbsumastre
  version: "1.0.0"
---

# Planificar un proyecto

Este skill ayuda a decidir **qué** construir, **en qué orden** y **cómo**, sin especificarlo todo de antemano. Combina tres ideas:

- **Mapa de historias y esqueleto andante**: se ve el producto entero, se empieza por un recorrido mínimo de punta a punta y se avanza en rebanadas verticales, cada una demostrable.
- **ADRs**: cada decisión técnica importante queda escrita con sus alternativas, y se toma en el último momento responsable, justo antes de la rebanada que la necesita.
- **Apetito y lo que queda fuera** (de Shape Up): cada rebanada tiene un límite de tiempo y una lista de lo que no hace, para que no crezca sin control.

El resultado es la carpeta `plan/` del proyecto, versionada con el código. La lee el skill `implementar-plan`, que construye la rebanada tarea a tarea y anota lo aprendido; con eso se vuelve aquí para dar forma a la siguiente.

```text
plan/
├── mapa.md                    # visión, apetito, lo que queda fuera, mapa de historias, rebanadas y estado, ideas aparcadas
├── decisiones/NNNN-tema.md    # un ADR por decisión
└── rebanadas/NN-nombre.md     # pitch + tareas + registro de implementación
```

Todo lo que se escribe para el usuario va en español. Cuando dice "pregunta", usa la herramienta de preguntas de tu agente si la tiene; si no, pregunta en texto. Las rutas `references/`, `assets/` y `scripts/` son relativas a la carpeta de este skill.

Este skill no escribe código de la aplicación ni hace commits: los commits los hace siempre el usuario.

## Paso 0: ¿hay una versión nueva de este skill?

Nunca bloquea: si algo falla, sigue con el paso 1 sin comentarlo.

Solo si la carpeta del skill es un checkout de git (`git -C <carpeta del skill> rev-parse` funciona): ejecuta `git -C <carpeta> fetch -q` y `git -C <carpeta> status -sb`. Si va por detrás del remoto, avisa y ofrece `git -C <carpeta> pull`; si actualiza, vuelve a leer este archivo, porque las instrucciones pueden haber cambiado.

Si no es un checkout, no compruebes nada: exigiría descargar y ejecutar un paquete de npm en cada uso solo para un aviso.

## Paso 1: detectar el modo

Ejecuta `ls -la`, `ls plan 2>/dev/null` y `git log --oneline -20 2>/dev/null`, y lee `AGENTS.md` si existe: ahí suelen estar el stack y las convenciones.

- **Inicio**: no hay `plan/`.
  - Si la carpeta está vacía o solo tiene el entorno (devcontainer, `AGENTS.md`), se planifica desde cero.
  - Si ya hay código, investígalo antes de proponer nada, como explica `references/mapa.md` ("Proyecto con código existente"). Planificar sin saber qué hay produce un plan que choca con el código.
- **Siguiente rebanada o revisión**: hay `plan/`. Lee `mapa.md` y el **Registro** de las rebanadas hechas o en curso: son lo aprendido al implementar (desviaciones, recortes, ideas aparcadas). Propón los ajustes que sugieran al mapa, al orden o a las decisiones antes de dar forma a la siguiente rebanada.
- **Funcionalidad o cambio nuevo**: hay `plan/` y el usuario trae algo que no estaba en el mapa. Se añade al mapa y se le da forma como una rebanada más.

Si hay una rebanada `en curso` y el usuario pide planificar otra cosa, avísale: lo normal es terminarla (o recortarla) antes de empezar otra.

## Paso 2: entender el proyecto (solo en el modo inicio)

Pregunta en un solo mensaje lo que no sepas ya, porque son preguntas independientes entre sí:

1. **Qué es** y qué problema resuelve, en dos o tres frases.
2. **Para quién**: quién lo va a usar y qué hace hoy sin él.
3. **Apetito global**: cuánto vale la pena dedicarle antes de replantearlo. Ofrece ejemplos ("un fin de semana", "unas semanas a ratos", "tres meses"). Si no lo sabe, propón uno según el tamaño de lo que describe.
4. **Lo que seguro que no** quiere (por ejemplo: "sin app móvil", "sin pagos de momento").
5. **Restricciones**: stack ya decidido (si no lo dice `AGENTS.md`), dónde se va a desplegar, plazos, integraciones obligatorias.

## Paso 3: el mapa (punto de control 1)

Lee `references/mapa.md`. Propón el mapa completo en el formato de `assets/mapa.md`: actividades, historias ordenadas, el esqueleto andante como rebanada 01 (salvo que la app ya funcione de punta a punta) y las demás rebanadas en orden, todas `pendiente` salvo la que se va a preparar.

Explica en pocas líneas por qué ese orden. Espera la aprobación o los cambios del usuario antes de seguir: el resto del trabajo depende de este mapa.

En los modos de revisión y funcionalidad nueva, propón solo los cambios del mapa (qué se añade, qué se mueve y por qué), no el mapa entero.

## Paso 4: decisiones de la siguiente rebanada

Lee `references/decisiones.md`. Enumera las decisiones que necesita **la siguiente rebanada** y que aún no están tomadas, y trátalas de una en una o de dos en dos: contexto, dos o tres opciones con pros y contras para este proyecto y tu recomendación. Aquí no se pregunta todo junto, como en el paso 2, porque cada decisión cambia las opciones de la siguiente.

Lo que dependa del estado actual de una herramienta externa (versiones, licencias, mantenimiento, precios), compruébalo en su documentación oficial antes de recomendarlo.

Cada decisión que lo merezca se convierte en un ADR (`assets/decision.md`). Las que no hagan falta para esta rebanada se dejan para más adelante: decidirlas ahora sería hacerlo con menos información.

## Paso 5: dar forma a la rebanada (puntos de control 2 y 3)

Lee `references/rebanada.md`.

1. Propón el **pitch**: problema, apetito, solución en trazo grueso, riesgos, lo que queda fuera, "hecha cuando" y decisiones. Espera la aprobación.
2. Con el pitch aprobado, propón las **tareas**. Espera la aprobación.

Si algo no se puede resolver ahora, márcalo con `[POR ACLARAR]` en su lugar. Mientras quede alguno, la rebanada sigue `pendiente`, porque implementarla sería implementar una suposición.

## Paso 6: escribir y comprobar

Escribe o actualiza los archivos a partir de `assets/`, sin los comentarios `<!-- -->` de las plantillas (son para quien escribe el plan, no para quien lo lee) y sin dejar marcadores `{{…}}`. Marca la rebanada como `con forma` en la tabla de `mapa.md`.

En modo inicio, puedes ir escribiendo `mapa.md` justo después del punto de control 1, para no perder lo acordado si la sesión se corta.

Después ejecuta `bash scripts/comprobar-plan.sh <carpeta del proyecto>` y corrige lo que señale. Los avisos (`!`) pueden ser intencionados; los errores (`✗`), no.

## Paso 7: integrar con el resto del proyecto

- **Entorno**: si no hay `.devcontainer/` y el stack ya está decidido, sugiere montar el entorno antes de implementar (el skill `configurar-entorno-desarrollo` lo hace a partir del stack del ADR).
- **AGENTS.md**: si existe y no menciona `plan/`, propón añadir una sección corta para que cualquier agente sepa que existe y cómo usarla. Añádela solo si el usuario acepta:

  ```markdown
  ## Plan

  El plan del proyecto está en `plan/`: `mapa.md` (rebanadas y su estado), `decisiones/` (ADRs) y `rebanadas/` (pitch, tareas y registro de cada una). Antes de cambiar la arquitectura, consulta los ADRs; si algo los contradice, propón uno nuevo en lugar de saltártelo.
  ```

## Paso 8: resumen final

Termina con un resumen breve:

- archivos creados o cambiados en `plan/`;
- decisiones tomadas (con su ADR) y las que quedan aplazadas;
- lo que queda `[POR ACLARAR]`, si algo;
- el siguiente paso: revisar y hacer commit de `plan/` y después pedir "implementa el plan" (skill `implementar-plan`), mejor en una sesión nueva, con el contexto limpio.

## Paso 9: aprender de esta ejecución

Si el usuario corrigió algo que el skill hizo mal o no previó (una pregunta, una sección de la plantilla, el orden de los pasos…), propón al final cómo incorporarlo siguiendo `references/aprender.md`. Si no hubo correcciones, omite este paso sin mencionarlo.
