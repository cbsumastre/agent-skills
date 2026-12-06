# Dar forma a una rebanada

"Dar forma" (del *shaping* de Shape Up) es pasar de una línea del mapa a algo que se puede implementar sin volver a preguntar lo esencial, pero sin atar los detalles que se deciden mejor con el código delante. La plantilla está en `assets/rebanada.md`.

## Las partes del pitch

- **Problema**: qué necesidad resuelve y por qué va ahora. Si no se puede decir en dos frases, la rebanada no está clara.
- **Apetito**: cuánto vale la pena dedicarle, no cuánto se estima que costará. Las unidades las elige el usuario (sesiones de trabajo, días, una semana…). Es la idea central de Shape Up: **tiempo fijo, alcance variable**. Si durante la implementación no cabe, se recorta alcance; no se estira el tiempo sin decidirlo.
- **Solución**: en trazo grueso. El flujo del usuario, las pantallas o endpoints principales y los datos, a alto nivel. Sin nombres de clases ni código: un pitch demasiado detallado suele estar equivocado en los detalles y le quita a quien implementa el margen para resolverlos bien.
- **Riesgos** (los *rabbit holes*): lo que puede hacer que la rebanada se desborde. Para cada uno, cómo se desactiva: una decisión ahora, un recorte o una primera tarea que lo explore.
- **Fuera de alcance**: lo que la rebanada no hace aunque parezca natural ("sin cancelar reservas", "sin diseño responsive"). Escribirlo evita que el agente que implementa lo añada "de paso".
- **Hecha cuando**: criterios que se pueden comprobar con un test o a mano. Si ayuda, en forma Dado/Cuando/Entonces. Al cerrar la rebanada se repasan uno a uno.
- **Decisiones**: los ADRs que usa.

Si algo queda sin resolver, márcalo con `[POR ACLARAR]` en el lugar exacto. Mientras quede alguno, la rebanada no pasa a `con forma`: `implementar-plan` se negaría a empezarla, porque implementaría una suposición.

## Las tareas

Se escriben después de aprobar el pitch, porque dependen de él.

- **Cada tarea cabe en un commit** y deja el proyecto funcionando: el usuario revisa y hace commit al terminar cada una.
- **Verticales también, si se puede**: mejor "reservar una pista (API + formulario + test)" que "todos los endpoints" y luego "todos los formularios".
- **Los tests van en la misma tarea que el código** que prueban, no en una tarea final de tests.
- **Si hay un riesgo**, la primera tarea lo desactiva (una prueba de concepto, una consulta a la API externa…), para que la sorpresa llegue cuando aún hay margen.
- **Verificación concreta**: un comando (`npm test`, `curl …`) o una comprobación manual precisa ("al abrir /pistas se ven las tres pistas de la semilla"). "Funciona" no es una verificación.
- **Entre tres y diez tareas.** Con más, probablemente la rebanada debería partirse en dos.

Formato fijo, porque lo leen `implementar-plan` y `scripts/comprobar-plan.sh`:

```markdown
- [ ] T1 — Crear la tabla de pistas con su migración y una semilla de tres pistas. Verificación: la migración se aplica en una base vacía.
- [ ] T2 — Endpoint GET /pistas que las devuelve. Verificación: test de integración en verde. Depende de: T1.
```

## La sección Registro

Se deja vacía. La escribe `implementar-plan` mientras implementa: tareas terminadas, desviaciones y lo aprendido. Al replanificar, es la principal fuente de información.
