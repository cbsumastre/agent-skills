# Mapa de historias, esqueleto andante y rebanadas

## El mapa de historias

Viene del *User Story Mapping* de Jeff Patton. Sirve para ver el producto entero de un vistazo y decidir el orden sin perder el conjunto, cosa que una lista plana de tareas no permite.

- **Actividades** (la columna vertebral): lo que hace el usuario, en el orden en que lo vive. En una app de reservas: "buscar pista", "reservar", "pagar", "gestionar mis reservas". Son verbos del usuario, no módulos técnicos ("backend", "base de datos"): si el mapa habla de capas, ha dejado de describir el producto.
- **Historias**: debajo de cada actividad, de más a menos esencial. La primera de cada actividad es la versión más sencilla que todavía tiene sentido ("ver las pistas libres de hoy"); las de abajo, mejoras ("filtrar por hora", "ver el precio").
- **Entre cinco y diez actividades** suele bastar. Si salen muchas más, probablemente hay historias disfrazadas de actividades.

Al proponer el mapa, escríbelo directamente en el formato de `assets/mapa.md`: el usuario lo revisa tal como se quedará.

## El esqueleto andante

La rebanada 01 es siempre el **esqueleto andante** (Alistair Cockburn): el recorrido más fino posible que atraviesa todas las piezas de la arquitectura, de la interfaz al almacenamiento y, si aplica, al despliegue, aunque apenas haga nada útil. En la app de reservas: una página que lista las pistas leídas de la base de datos real, servida por el backend real, arrancando en el devcontainer.

Por qué primero:

- Demuestra pronto que el stack y el entorno encajan. Los problemas de integración (CORS, migraciones, variables de entorno, el compose) salen en la primera semana, no en la última.
- A partir de ahí, cada rebanada añade algo a una aplicación que ya funciona, en lugar de montar piezas que se unen al final.
- Obliga a tomar pronto las decisiones de arquitectura que de verdad no se pueden aplazar, y solo esas.

El esqueleto no es un prototipo de usar y tirar: es código de verdad, con sus tests, solo que muy poco.

## Qué hace buena a una rebanada

- **Vertical**: cruza las capas que hagan falta para entregar algo que se pueda usar o enseñar. "Crear todos los modelos" es horizontal y no se puede demostrar; "reservar una pista sin pagar" es vertical.
- **Demostrable**: al terminarla, se puede enseñar algo que funciona (una pantalla, una llamada a la API, un comando).
- **Cabe en su apetito**: si no cabe, se parte o se recorta, en lugar de estirarla.
- **Aporta valor o reduce riesgo**: si no hace ninguna de las dos cosas, sobra o va más adelante.

## El orden

1. El esqueleto andante.
2. Después, lo que más riesgo tiene (lo que no se sabe si se puede hacer, o cómo), porque descubrirlo tarde sale caro.
3. Luego, lo que más valor da al usuario.
4. Al final, los pulidos.

El orden de la tabla de `mapa.md` es el orden de trabajo. El número es solo el identificador y no cambia al reordenar; una rebanada nueva toma el siguiente número libre aunque vaya antes que otras.

## Proyecto con código existente

No se planifica como si estuviera vacío. Antes de proponer nada:

- Lee `AGENTS.md`, `README.md`, los archivos del gestor de dependencias (`package.json`, `pom.xml`…) y la estructura de carpetas, y repasa `git log --oneline -20`.
- Lo que ya funciona entra en el mapa como historias seguidas de "(existente)", sin rebanada. Así el mapa muestra el producto entero, no solo lo que falta.
- No hay esqueleto andante si la aplicación ya funciona de punta a punta. La primera rebanada es directamente la de más riesgo o valor.

## Funcionalidad o cambio nuevo en un plan existente

- Si es una actividad nueva del usuario, añádela al mapa en su lugar del recorrido; si no, añade las historias a la actividad que corresponda.
- Crea una o varias rebanadas pendientes y colócalas en la tabla según el orden de arriba. Pregunta al usuario si va antes o después de lo que ya estaba previsto: es una decisión de producto, no técnica.
