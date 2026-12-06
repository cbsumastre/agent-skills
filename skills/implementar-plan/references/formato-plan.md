# Formato de la carpeta plan/

Lo crea el skill `planificar-proyecto`; este archivo resume lo que `implementar-plan` necesita saber para leerlo y actualizarlo. Si el skill de planificar cambia el formato, este resumen debe cambiar con él.

```text
plan/
├── mapa.md                    # visión, apetito, lo que queda fuera, mapa de historias, rebanadas y estado, ideas aparcadas
├── decisiones/NNNN-tema.md    # ADRs: una decisión técnica por archivo
└── rebanadas/NN-nombre.md     # pitch + tareas + registro de una rebanada
```

## mapa.md

- La sección `## Rebanadas` tiene una tabla `| Nº | Rebanada | Estado | Archivo |`. **El orden de la tabla es el orden de trabajo**; el número solo identifica.
- **Estados**: `pendiente` (sin archivo o con un borrador), `con forma` (lista para implementar), `en curso` y `hecha`. El estado se lleva **solo** en esta tabla, no en el archivo de la rebanada.
- `## Ideas aparcadas`: lo que surge y no entra ahora, en una lista.

## rebanadas/NN-nombre.md

Secciones: Problema, Apetito, Solución, Riesgos, Fuera de alcance, Hecha cuando (criterios con casillas `- [ ]`), Decisiones (enlaces a ADRs), Tareas y Registro.

Tareas, con formato fijo:

```markdown
- [ ] T1 — <qué se hace>. Verificación: <cómo se comprueba>.
- [ ] T2 — <qué se hace>. Verificación: <cómo se comprueba>. Depende de: T1.
```

Registro, una línea con fecha por tarea terminada o por desviación:

```markdown
- 2026-11-13 · T1 hecha. La semilla usa tres pistas fijas.
- 2026-11-13 · T2 desviación: la API de horarios no permite filtrar por día; se filtra en el backend (dentro del apetito).
```

## decisiones/NNNN-tema.md

Contexto, Opciones, Decisión y Consecuencias, con una línea `- Estado: propuesta | aceptada | sustituida por NNNN`. Lo que dice un ADR aceptado es la forma acordada de hacer las cosas.

## Qué puede cambiar implementar-plan y qué no

Puede cambiar lo que refleja el **avance**:

- el estado de la rebanada en la tabla de `mapa.md`;
- las casillas de tareas y de "Hecha cuando";
- el Registro;
- las Ideas aparcadas.

Partir una tarea en `T3a` y `T3b` dentro del apetito también está permitido, siempre que se anote en el Registro.

No cambia lo que es **planificación**: problema, apetito, solución, lo que queda fuera, los criterios en sí, los ADRs y el orden del mapa. Eso se decide con el usuario mediante `planificar-proyecto`. Si se cambiara en silencio al implementar, el plan dejaría de ser un acuerdo y pasaría a ser una crónica.

Si existe `scripts/comprobar-plan.sh` en el skill `planificar-proyecto` (normalmente al lado de esta carpeta de skills), se puede ejecutar para comprobar que `plan/` sigue bien formado tras actualizarlo.
