NOTAS DE PUBLICACIÓN (no copiar a LinkedIn)
- Formato: publicación de LinkedIn en texto plano (LinkedIn no renderiza Markdown). Límite: 3.000 caracteres; este texto ronda los 2.200.
- Sustituye [ENLACE AL ARTÍCULO] por la URL de dev.to o Medium. Los enlaces en el cuerpo reducen el alcance en algunos casos: si prefieres, pégalo como primer comentario.
- Si quieres un artículo largo en LinkedIn, usa mejor el fichero de dev.to o Medium; este es el post corto que lo acompaña.

===== COPIAR DESDE AQUÍ =====

Empezar un proyecto no es solo generar una aplicación.

Antes de la primera funcionalidad hay que decidir dónde se ejecuta el código, cómo arranca la base de datos y qué instrucciones siguen los agentes de IA. Si se lo pides a un agente sin un procedimiento compartido, cada conversación puede producir un entorno distinto.

Por eso he escrito sobre configurar-entorno-desarrollo, una skill (estándar Agent Skills) que convierte una forma de preparar proyectos en instrucciones reutilizables para agentes de código.

Lo que me parece más interesante:

→ Tres modos: nuevo proyecto, ajuste de uno existente (con ediciones mínimas, respetando tus personalizaciones) y preparación del repositorio para GitHub.

→ Docker Compose desde el primer día, incluso sin base de datos: añadir PostgreSQL o Redis después no cambia cómo arranca el entorno.

→ El código de la app se genera dentro del contenedor, así que el anfitrión no necesita todos los runtimes.

→ Un único AGENTS.md con las reglas comunes; lo específico de cada agente, en sus propios archivos.

→ No monta por defecto el socket de Docker del anfitrión: un devcontainer no aísla al agente por sí solo.

→ Consulta las versiones con un script en vez de pedirle al modelo que las recuerde.

Y también sus límites: un archivo válido no demuestra que el entorno funcione de extremo a extremo, las versiones fijadas no garantizan reproducibilidad absoluta y la revisión humana sigue siendo necesaria.

La idea de fondo: automatizar el entorno no es solo crear archivos, es hacer explícita una forma de trabajar.

Artículo completo: [ENLACE AL ARTÍCULO]
Repositorio (MIT): https://github.com/cbsumastre/agent-skills

¿Cómo preparáis vosotros el entorno cuando trabajáis con agentes de código?

#IA #Docker #Devcontainers #AgentesDeIA #DesarrolloDeSoftware
