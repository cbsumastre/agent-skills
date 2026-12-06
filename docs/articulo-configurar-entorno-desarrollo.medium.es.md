<!--
NOTAS DE PUBLICACIÓN (no copiar a Medium)
- Pega desde la línea "# Un entorno..." en adelante. El título y el subtítulo se pegan en sus campos.
- Medium no tiene tablas ni H3: la tabla se ha convertido en lista y los subapartados van en negrita.
- Etiquetas (máx. 5): Inteligencia artificial, Desarrollo de software, Docker, Herramientas de desarrollo, Productividad
- Para los bloques de código, pega el texto y escribe ``` en una línea nueva, o usa el icono de código.
- Si publicas también la versión en inglés, enlaza una con otra al final.
-->

# Un entorno de desarrollo también necesita instrucciones: así funciona configurar-entorno-desarrollo

## Devcontainers, agentes de código, servicios y convenciones compartidas: una skill para no volver a explicar cómo empieza cada proyecto.

Empezar un proyecto no consiste solo en generar una aplicación.

Antes de escribir la primera funcionalidad hay que decidir dónde se ejecutará el código, qué herramientas necesita el equipo, cómo arrancará la base de datos y qué instrucciones seguirán los agentes de IA.

Podemos resolverlo a mano. Podemos copiar la configuración del proyecto anterior. O podemos pedírselo a un agente y confiar en que recuerde todas nuestras preferencias.

El problema de esta última opción es que, sin un procedimiento compartido, cada conversación puede producir un entorno distinto.

La skill [configurar-entorno-desarrollo](https://github.com/cbsumastre/agent-skills/tree/main/skills/configurar-entorno-desarrollo) intenta resolver precisamente eso: **convertir una forma de preparar y mantener proyectos en instrucciones reutilizables para agentes de código**.

No genera la aplicación ni pretende sustituir las herramientas de cada framework. Su trabajo es preparar el lugar donde vamos a desarrollarla.

## Qué es una skill y por qué no basta con un prompt

Una skill compatible con el estándar [Agent Skills](https://agentskills.io) es una carpeta que contiene instrucciones y, cuando hacen falta, referencias, scripts y plantillas.

En este caso, la estructura separa cuatro responsabilidades:

```
configurar-entorno-desarrollo/
├── SKILL.md
├── references/
├── scripts/
└── assets/
```

- **SKILL.md** explica cuándo intervenir y qué procedimiento seguir.
- **references/** contiene las guías específicas de stacks, agentes y servicios.
- **scripts/** resuelve tareas concretas, como consultar versiones.
- **assets/** aporta las plantillas del entorno.

La diferencia frente a un prompt largo no está solo en guardar el texto. Está en **organizar el conocimiento y combinar instrucciones con piezas ejecutables**.

El agente interpreta el proyecto y adapta los archivos. Los scripts y las plantillas evitan que tenga que improvisar cada detalle.

Esto también marca una diferencia frente a un generador tradicional: una skill ofrece más flexibilidad, pero su resultado sigue dependiendo de cómo el agente interprete y ejecute las instrucciones.

## Tres modos para tres momentos del proyecto

El nombre importa: configurar-entorno-desarrollo no se limita al primer día.

Tiene tres modos de trabajo:

- **Nuevo** — No existe .devcontainer/. Objetivo: preparar el entorno inicial.
- **Ajuste** — El entorno ya existe. Objetivo: modificarlo respetando las personalizaciones.
- **GitHub** — Se va a compartir o publicar el repositorio. Objetivo: revisar su preparación y sus medidas de protección.

Esta separación evita tratar un proyecto con meses de trabajo como si fuera una carpeta vacía.

**Nuevo: preparar primero, generar después**

En un proyecto nuevo, la skill recoge las decisiones que faltan: stack, agentes, servicios, MCPs, extensiones y preferencias.

Las preguntas se concentran en un mensaje y llevan valores por defecto cuando tiene sentido. La intención es reducir las interrupciones, no sustituir las decisiones del usuario.

Con esas respuestas prepara una estructura similar a esta:

```
.devcontainer/
├── docker-compose.yaml
├── Dockerfile
├── devcontainer.json
└── post-create.sh

AGENTS.md
.gitignore
tmp/
```

A ella se añaden los archivos específicos de los agentes y las integraciones elegidas.

Hay una decisión especialmente útil: **el código de la aplicación se genera después, dentro del contenedor**.

Así, la máquina anfitriona no necesita tener instalados todos los runtimes de los proyectos. El entorno aporta las herramientas, y después se utiliza el generador habitual del framework.

Si ya existe código, la skill debe respetarlo y deducir el stack a partir de sus manifiestos.

**Ajuste: cambiar sin regenerar**

El modo ajuste comienza leyendo lo que existe.

Revisa el devcontainer, los servicios, las instrucciones y la configuración de los agentes. A partir de ese inventario propone cambios y aplica los aceptados mediante ediciones mínimas.

Por ejemplo:

> Añade Redis al devcontainer y conserva el resto de la configuración.

Esto no debería traducirse en reemplazar el archivo de Compose con una plantilla nueva. Requiere incorporar el servicio y mantener coherentes sus variables, conexiones e instrucciones.

La regla central es sencilla:

> Lo que el agente no reconoce puede ser una personalización del usuario, no un error que deba corregir.

También distingue las actualizaciones de mantenimiento de cambios más delicados. Actualizar una herramienta no plantea el mismo riesgo que cambiar la versión mayor de PostgreSQL y tener que migrar sus datos.

**GitHub: preparar no es publicar automáticamente**

El tercer modo aborda un momento que suele quedar fuera del montaje inicial: compartir el repositorio.

Incluye una revisión de aspectos como:

- Secretos en los archivos y en el historial.
- Protección de la rama principal.
- Secrets utilizados por los workflows.
- Permisos de GitHub Actions.
- Avisos de dependencias vulnerables.
- Licencia y documentación para contribuir.

Su función es asesorar y aplicar lo que el usuario confirme, comprobando qué permite su plan de GitHub.

**No hace commits ni push.** Los valores de los secretos tampoco deben pasar por el chat: el usuario los introduce mediante las herramientas correspondientes.

Esta revisión ayuda a evitar descuidos, pero no debe confundirse con una auditoría de seguridad exhaustiva.

## Por qué utiliza Compose incluso sin base de datos

Una de las decisiones más características es usar Docker Compose también cuando solo existe el contenedor de desarrollo.

Puede parecer una capa innecesaria. Sin embargo, mantiene una estructura estable desde el principio.

Si más adelante necesitamos PostgreSQL o Redis, añadimos servicios al mismo archivo en lugar de cambiar la forma de arrancar el entorno.

Dentro de la red de Compose, los servicios se alcanzan por su nombre:

```
postgres:5432
redis:6379
```

Esto evita una confusión habitual: dentro del contenedor de desarrollo, localhost no es el contenedor de PostgreSQL ni la máquina anfitriona.

Por defecto, los servicios no publican sus puertos directamente. Cuando hace falta acceder desde el anfitrión, la configuración contempla el reenvío mediante VS Code.

## Agentes dentro del contenedor, pero sin acceso ilimitado al anfitrión

La skill contempla Claude Code y opencode como opciones predeterminadas, y permite elegir otros agentes o quitar los que no se necesiten.

Ejecutarlos dentro del entorno acerca sus herramientas a las del proyecto, pero conviene no exagerar lo que eso significa.

**Un devcontainer no convierte automáticamente al agente en un proceso completamente aislado.** El código está montado dentro del contenedor y puede haber credenciales o conexiones de red disponibles.

Por eso resulta relevante que la configuración no monte por defecto el socket de Docker del anfitrión.

Acceder a ese socket puede permitir crear contenedores con acceso al sistema anfitrión. La skill lo contempla como una opción explícita para necesidades como Testcontainers, explicando su riesgo.

También utiliza volúmenes por proyecto para conservar configuración y sesiones de las herramientas al reconstruir el entorno. Esa persistencia evita repetir logins, aunque implica que esos volúmenes contienen información que merece protección.

## AGENTS.md: instrucciones comunes, configuraciones diferentes

Cuando se alternan agentes, aparece otro problema: cada uno puede recibir una versión distinta de las reglas del proyecto.

configurar-entorno-desarrollo concentra las instrucciones comunes en AGENTS.md: entorno, comandos, convenciones, temporales y límites de actuación.

Lo específico de una herramienta queda en sus archivos correspondientes. Por ejemplo, CLAUDE.md importa las instrucciones comunes y añade las particularidades de Claude Code.

Hay una distinción importante detrás de este reparto:

> Una instrucción escrita en Markdown no sustituye una configuración de permisos.

Pedir al agente que actúe con cuidado y configurar qué puede ejecutar son medidas diferentes. Necesitamos ambas.

Con los servidores MCP ocurre algo parecido: compartir la intención no significa compartir el formato. La skill mantiene los mismos servidores elegidos en los archivos que necesita cada agente.

## Versiones consultadas y validaciones: menos improvisación

Otra decisión acertada es no pedir al modelo que recuerde las versiones actuales.

El procedimiento incluye un script para consultar las herramientas que fijan las plantillas. Si una consulta falla, contempla valores de respaldo y exige indicarlo en el resumen.

También pide comprobar:

- Sintaxis de los scripts.
- Archivos JSON y TOML.
- Configuración de Compose.
- Configuración del devcontainer.
- Marcadores de plantilla sin sustituir.

Estas comprobaciones detectan errores importantes, pero tienen límites.

**Que un archivo sea válido no demuestra que el entorno funcione de extremo a extremo.** Hay que construirlo, abrirlo y probar las integraciones. El repositorio incluye herramientas para validar y construir entornos generados, además de recomendar pruebas con distintos agentes.

Tampoco debemos confundir versiones fijadas con reproducibilidad absoluta: las imágenes base, las features y las descargas externas pueden seguir introduciendo cambios si no están completamente inmovilizadas.

## Cómo empezar a utilizarla

El repositorio documenta su instalación mediante el CLI de skills:

```
npx skills add cbsumastre/agent-skills --skill configurar-entorno-desarrollo -g
```

Conviene revisar los requisitos y las opciones del [README](https://github.com/cbsumastre/agent-skills#readme), especialmente la instalación para cada agente.

Una petición inicial podría ser:

> Monta el entorno para una API con FastAPI y PostgreSQL. Quiero trabajar con Codex y no necesito Docker dentro del contenedor.

Más adelante:

> Revisa el entorno y propón las actualizaciones necesarias sin cambiar versiones mayores.

Y antes de compartirlo:

> Prepara el repositorio para GitHub. Enséñame los cambios antes de aplicarlos.

Son ejemplos de uso, no resultados de una prueba o un benchmark.

## Lo que aporta y lo que no intenta resolver

Su mayor valor no es producir un Dockerfile más rápido. Es **mantener relacionadas decisiones que normalmente quedan repartidas entre archivos y conversaciones**.

Tiene sentido cuando se crean varios proyectos, se alternan agentes o se quiere conservar una forma de trabajo consistente.

También tiene costes: Docker consume recursos, las integraciones evolucionan y las referencias necesitan mantenimiento. Además, incorpora preferencias concretas —VS Code, Compose o determinadas convenciones— que no tienen por qué encajar en todos los equipos.

No es una solución de despliegue, un sistema de CI completo ni un sustituto de la revisión humana.

Es un procedimiento reutilizable para preparar y cuidar el entorno de desarrollo.

## Conclusión

La idea más interesante de configurar-entorno-desarrollo no es pedirle a una IA que configure herramientas.

Es dejar de explicar desde cero cómo queremos trabajar.

Una buena skill conserva decisiones, documenta sus motivos y establece límites. Las plantillas aportan estructura; los scripts resuelven tareas concretas; el agente adapta el procedimiento al proyecto.

El resultado sigue necesitando revisión y pruebas. Pero el punto de partida deja de depender de una conversación improvisada.

**Automatizar el entorno no consiste solo en crear archivos: consiste en hacer explícita una forma de trabajar.**

---

Repositorio: [cbsumastre/agent-skills](https://github.com/cbsumastre/agent-skills) · Licencia: MIT
