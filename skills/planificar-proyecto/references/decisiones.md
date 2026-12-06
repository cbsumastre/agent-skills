# Decisiones (ADRs)

Un ADR (*Architecture Decision Record*) es un archivo corto con una decisión técnica, las alternativas que se valoraron y el porqué. Su valor aparece meses después, cuando alguien (el usuario, otro agente) pregunta "¿por qué esto se hizo así?" y la respuesta está escrita, en lugar de deducirse del código.

## Cuándo merece un ADR

Escribe uno si se cumple alguna de estas condiciones:

- **Cuesta revertirla**: base de datos, framework, forma de autenticación, estructura del repositorio, proveedor de pagos.
- **Afecta a varias rebanadas**.
- **Había alternativas razonables** y alguien podría volver a proponer la descartada.

No lo merecen las decisiones baratas de cambiar (el nombre de una tabla, una librería de fechas). Si conviene dejarlas escritas, basta una línea en la solución del pitch.

## El último momento responsable

Decide cada cosa cuando no decidirla bloquearía la siguiente rebanada o cerraría opciones, y no antes. Si se decide antes, se hace con menos información de la que habrá después. Por eso, en cada sesión de planificación, solo se escriben los ADRs que necesita **la próxima rebanada**. El resto de cuestiones abiertas puede anotarse en "Riesgos" o en las rebanadas pendientes.

Excepción: el stack. Si `AGENTS.md` ya lo fija (lo deja así `configurar-entorno-desarrollo`), no lo vuelvas a preguntar: recógelo como ADR `0001` con las alternativas que tenga sentido mencionar y marca el contexto como "decidido al montar el entorno".

## Cómo plantear cada decisión al usuario

1. El contexto en una o dos frases: qué hay que decidir y por qué ahora.
2. Dos o tres opciones reales con sus pros y contras **para este proyecto**, no en general.
3. Tu recomendación y el motivo principal.
4. El usuario decide. Si duda, ofrece aplazarla (si se puede) o resolver la duda con una primera tarea de exploración (*spike*) en la rebanada.

Si una opción depende del estado actual de una herramienta externa (versión, licencia, si sigue mantenida, precio), compruébalo en su documentación oficial antes de recomendarla: los datos de memoria pueden estar desfasados.

Una o dos decisiones por mensaje. Cada respuesta puede cambiar las opciones de la siguiente, así que preguntarlas todas juntas obligaría a rehacer la mitad.

## Formato y numeración

- `plan/decisiones/NNNN-tema.md`: cuatro cifras, consecutivas desde `0001`, y el tema en minúsculas con guiones (`0002-base-de-datos.md`). Plantilla en `assets/decision.md`.
- **Estados**: `propuesta` (planteada, sin decidir), `aceptada` y `sustituida por NNNN`.
- Una rebanada no puede estar `con forma` si cita un ADR `propuesta`: aún no se sabe cómo hacerla.
- **Una decisión aceptada no se reescribe.** Si cambia, crea un ADR nuevo que explique el cambio y en el antiguo cambia solo el estado a `sustituida por NNNN`. Así se conserva por qué se pensó distinto entonces, que suele ser tan útil como la decisión nueva.
- Las rebanadas citan los ADRs que usan con un enlace relativo (`../decisiones/0002-base-de-datos.md`). `scripts/comprobar-plan.sh` comprueba que existan.
