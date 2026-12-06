---
name: implementar-plan
description: Implementa, tarea a tarea, la rebanada en curso del plan que hay en la carpeta plan/ del proyecto (el que crea planificar-proyecto) - lee el pitch y los ADRs, programa cada tarea con sus tests, la verifica, la marca como hecha y se para tras cada una para que el usuario la revise y haga el commit con el mensaje que le propone. Al acabar la rebanada comprueba sus criterios y la cierra. Respeta el apetito y lo que queda fuera, y para si algo contradice el plan. Úsalo cuando el proyecto tenga plan/ y el usuario quiera avanzar en él, aunque no lo nombre - "implementa el plan", "sigue con la siguiente tarea", "empieza la rebanada 2", "continúa con el plan", "¿qué toca ahora?". No lo uses para decidir qué hacer o cómo (eso es planificar-proyecto), para montar el entorno, para cambios sueltos que no están en el plan, revisar código ni hacer commits.
license: MIT
compatibility: Cualquier agente compatible con Agent Skills. Necesita un proyecto con la carpeta plan/ creada por el skill planificar-proyecto.
metadata:
  author: cbsumastre
  version: "1.0.0"
---

# Implementar el plan

Este skill construye, tarea a tarea, la rebanada que `planificar-proyecto` dejó lista en `plan/`. El plan es un acuerdo con el usuario: este skill lo ejecuta, anota lo que aprende por el camino y, cuando la realidad no encaja, para y lo consulta en lugar de improvisar.

Tras **cada tarea** se para, para que el usuario revise y haga el commit. Así cada commit es pequeño y revisable, y el usuario puede corregir el rumbo antes de que un error se propague a las tareas siguientes. Solo se encadenan varias tareas si el usuario lo pide expresamente, y solo esa vez.

Todo lo que se escribe para el usuario va en español. Cuando dice "pregunta", usa la herramienta de preguntas de tu agente si la tiene; si no, pregunta en texto. Las rutas `references/` son relativas a la carpeta de este skill. Lee `references/formato-plan.md` antes de tocar nada de `plan/`.

Los commits los hace siempre el usuario: nunca ejecutes `git commit` ni `git push`.

## Paso 0: ¿hay una versión nueva de este skill?

Nunca bloquea: si algo falla, sigue con el paso 1 sin comentarlo.

Solo si la carpeta del skill es un checkout de git (`git -C <carpeta del skill> rev-parse` funciona): ejecuta `git -C <carpeta> fetch -q` y `git -C <carpeta> status -sb`. Si va por detrás del remoto, avisa y ofrece `git -C <carpeta> pull`; si actualiza, vuelve a leer este archivo, porque las instrucciones pueden haber cambiado.

Si no es un checkout, no compruebes nada: exigiría descargar y ejecutar un paquete de npm en cada uso solo para un aviso.

## Paso 1: localizar el trabajo

Lee `plan/mapa.md`:

- Si hay una rebanada `en curso`, es esa. Si hay varias, pregunta con cuál seguir.
- Si no, la primera `con forma` según el orden de la tabla. Si el usuario nombró otra ("empieza la rebanada 3"), esa, siempre que esté `con forma`.

Para y propón usar `planificar-proyecto` (mejor en esa misma sesión, antes de programar) en cualquiera de estos casos, explicando el motivo:

- no existe `plan/`;
- ninguna rebanada está `con forma`;
- la rebanada tiene algún `[POR ACLARAR]`;
- la rebanada cita un ADR que sigue en `propuesta`.

Implementar en esas condiciones sería implementar una suposición.

## Paso 2: preparar

1. Lee el archivo de la rebanada entero y los ADRs que cita.
2. Lee `AGENTS.md` (y `CLAUDE.md` u otros archivos de instrucciones del agente, si los hay): comandos de test, lint y build, convenciones de código y de commits.
3. Si la rebanada está `en curso`, lee su **Registro** para saber dónde se quedó. Ejecuta `git status`: si la última tarea marcada como hecha tiene cambios sin commit, recuérdaselo al usuario antes de seguir, para no mezclar dos tareas en un commit.
4. Revisa el código que van a tocar las tareas: estructura, patrones existentes y tests. Si es el esqueleto andante, recuerda que su objetivo es atravesar todas las capas con lo mínimo, no completar ninguna.
5. Si la rebanada estaba `con forma`, márcala como `en curso` en la tabla de `mapa.md`.

## Paso 3: implementar una tarea

Toma la primera tarea sin marcar cuyas dependencias estén hechas.

1. **Implementa** solo lo que pide la tarea, con sus tests, siguiendo las convenciones del proyecto. Si la tarea o el pitch lo piden, o el usuario trabaja con TDD (por ejemplo, tiene el skill `test-driven-development`), escribe primero el test.
2. **Verifica**: la verificación que indica la tarea, más los tests, el lint y el build que indique `AGENTS.md`, en lo que afecte al cambio. Si falla y no lo resuelves tras un par de intentos razonables, sigue `references/desviaciones.md`.
3. **Actualiza el plan**: marca la tarea `[x]` y añade su línea al Registro (fecha, tarea y, si las hubo, decisiones menores o desviaciones).
4. **Para** con un resumen corto:

   ```text
   T2 hecha: <qué se ha hecho, en una o dos frases>.
   Verificación: <comandos y resultado>.
   Cómo probarlo: <qué abrir o ejecutar para verlo>.
   Desviaciones: <si las hubo, o "ninguna">.

   Commit propuesto:
     git add -- <archivos de la tarea, plan/ incluido>
     git commit -m "<mensaje>"

   ¿Sigo con T3?
   ```

   El mensaje sigue la convención de commits de `AGENTS.md`; si no la hay, Conventional Commits en el idioma del proyecto. Los cambios de `plan/` de esa tarea van en el mismo commit, para que el historial de git y el plan cuenten lo mismo.

5. **Espera** a que el usuario diga que siga. Si pide cambios en la tarea, aplícalos, vuelve a verificar y para otra vez.

Durante todo el paso, si algo no encaja con el plan (la tarea crece, no cabe en el apetito, choca con un ADR, falta información, aparece una idea o un bug ajeno), sigue `references/desviaciones.md`. Ninguna desviación pasa en silencio.

## Paso 4: cerrar la rebanada

Cuando no quedan tareas sin marcar:

1. Comprueba uno a uno los criterios de "Hecha cuando", con un test o a mano, y marca los que se cumplen. Si alguno no se cumple, díselo al usuario y propón una tarea más o un recorte (`references/desviaciones.md`).
2. Explica cómo hacer la **demostración**: qué arrancar y qué mirar para ver la rebanada funcionando.
3. Marca la rebanada como `hecha` en la tabla de `mapa.md`.
4. Añade al Registro una línea "Aprendido:" con lo que conviene tener en cuenta al planificar las siguientes (algo que costó más de lo esperado, una decisión que habría que revisar, ideas aparcadas importantes).
5. Si existe el script `comprobar-plan.sh` del skill `planificar-proyecto`, ejecútalo sobre el proyecto.
6. Propón el último commit (cierre de la rebanada) y, como siguiente paso, `planificar-proyecto` para revisar el mapa con lo aprendido y dar forma a la siguiente rebanada.

## Paso 5: aprender de esta ejecución

Si el usuario corrigió algo que el skill hizo mal o no previó (el formato del resumen, una verificación que faltaba, una parada de más o de menos…), propón al final cómo incorporarlo siguiendo `references/aprender.md`. Si no hubo correcciones, omite este paso sin mencionarlo.
