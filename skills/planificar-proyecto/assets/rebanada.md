<!--
Plantilla de una rebanada: plan/rebanadas/NN-nombre.md. Es el "pitch" (el problema y la forma de la
solución) más las tareas para implementarla. El estado no va aquí, sino en la tabla de plan/mapa.md.
Quita estos comentarios al generar.
-->
# {{NN}}. {{Nombre de la rebanada}}

## Problema

{{Qué necesidad resuelve y por qué va ahora y no después}}

## Apetito

<!-- Un límite, no una estimación: si no cabe, se recorta el alcance; el tiempo no se amplía. -->
{{Por ejemplo: "dos sesiones de trabajo"}}

## Solución

<!--
En trazo grueso: flujo, pantallas, endpoints o datos a alto nivel. Sin detalle de implementación, que
se decide al programar con el código delante; demasiado detalle aquí suele estar equivocado.
-->
{{…}}

## Riesgos

<!-- Lo que puede hacer que la rebanada se desborde, y cómo se desactiva antes de empezar o en la primera tarea. -->
- {{Riesgo}} → {{cómo se desactiva}}

## Fuera de alcance

- {{Lo que esta rebanada no hace, aunque parezca natural hacerlo}}

## Hecha cuando

<!-- Criterios que se pueden comprobar (con un test o a mano), no deseos. Al cerrar la rebanada se marcan uno a uno. -->
- [ ] {{Criterio verificable}}

## Decisiones

- [{{NNNN}}. {{Título}}](../decisiones/{{NNNN-tema}}.md)

## Tareas

<!--
Cada tarea cabe en un commit e incluye sus tests. Formato fijo, porque implementar-plan y
comprobar-plan.sh lo leen: "- [ ] T<n> — <qué>. Verificación: <cómo>." y, si hace falta,
"Depende de: T<n>."
-->
- [ ] T1 — {{Qué se hace}}. Verificación: {{cómo se comprueba}}.
- [ ] T2 — {{Qué se hace}}. Verificación: {{cómo se comprueba}}. Depende de: T1.

## Registro

<!-- Lo escribe implementar-plan: una línea con fecha por tarea terminada y por cada desviación del plan. -->
