<!--
Plantilla de plan/mapa.md. Es la vista de conjunto del proyecto y el índice del plan: cualquier
agente (o el usuario meses después) empieza leyendo este archivo. Quita estos comentarios al generar.
-->
# Plan de {{proyecto}}

## Visión

{{Qué problema resuelve, para quién y qué cambia para ellos, en dos o tres frases}}

## Apetito

<!--
Cuánto vale la pena dedicar al conjunto antes de replantearlo, no cuánto se estima que costará.
Es un límite: sirve para decidir qué entra y qué no.
-->
{{Por ejemplo: "unas seis semanas a ratos" o "un fin de semana"}}

## Fuera de alcance

<!-- Los no-gos: lo que se ha decidido no hacer. Escribirlo evita que vuelva a aparecer en cada rebanada. -->
- {{Lo que este proyecto no va a hacer, al menos por ahora}}

## Mapa de historias

<!--
Cada "###" es una actividad del usuario, en el orden en que la vive (la columna vertebral del mapa).
Debajo, sus historias de más a menos esencial. Entre paréntesis, la rebanada que la entrega; sin
paréntesis, aún no está asignada a ninguna.
-->
### 1. {{Actividad}}

- {{Historia}} (R01)
- {{Historia}}

## Rebanadas

<!--
El orden de la tabla es el orden en que se van a hacer; el número solo identifica la rebanada y no
cambia aunque se reordene. Estados: pendiente (solo esta línea), con forma (tiene archivo con pitch y
tareas, lista para implementar), en curso, hecha. El estado se lleva solo aquí, no en el archivo de la
rebanada, para que no haya dos fuentes que se contradigan.
-->
| Nº | Rebanada | Estado | Archivo |
| --- | --- | --- | --- |
| 01 | {{Esqueleto andante: recorrido mínimo de punta a punta}} | con forma | [01-esqueleto-andante.md](rebanadas/01-esqueleto-andante.md) |
| 02 | {{Siguiente rebanada}} | pendiente | — |

## Ideas aparcadas

<!-- Lo que surge por el camino y no entra ahora. Se revisa al replanificar; nada de aquí se implementa sin pasar por el mapa. -->
- {{Idea}}
