# Ollama (modelos de IA locales en el anfitrión)

Para cualquier stack con IA (LangChain4j, Spring AI, Python, Node…) cuando el usuario dice en el paso 2 que usa Ollama. Ollama corre en la máquina anfitriona, no en el contenedor: allí tiene la GPU y los modelos descargados, que ocupan mucho y se comparten entre proyectos.

Datos comprobados en la documentación oficial de Ollama (docs.ollama.com/faq) el 2026-11-12.

## Conectar el contenedor con Ollama

- Variable en `environment` del servicio `dev` del compose:

  ```yaml
  # Ollama corre en el anfitrión (references/ollama.md). Puerto por defecto de Ollama: 11434.
  OLLAMA_BASE_URL: http://host.docker.internal:11434
  ```

- **macOS:** funciona tal cual: Docker Desktop lleva `host.docker.internal` hasta el Mac.
- **Linux:** Ollama escucha por defecto solo en `127.0.0.1`, y el contenedor llega por la interfaz del puente de Docker, así que no lo ve. Hay que hacer que escuche en todas las interfaces, una sola vez en la máquina:

  ```bash
  sudo systemctl edit ollama.service
  # En [Service], añadir: Environment="OLLAMA_HOST=0.0.0.0:11434"
  sudo systemctl daemon-reload && sudo systemctl restart ollama
  ```

  Así Ollama queda también accesible desde la red local, salvo que el cortafuegos lo impida. Díselo al usuario en el resumen, con estos comandos, para que decida.

Para comprobarlo desde el contenedor: `curl -s $OLLAMA_BASE_URL/api/tags` debe listar los modelos.

## AGENTS.md

En la sección de entorno:

```markdown
- Ollama corre en el anfitrión, accesible desde el contenedor en `$OLLAMA_BASE_URL` (`http://host.docker.internal:11434`). Modelos que usa el proyecto: {{modelos}}. Si faltan, se descargan en el anfitrión con `ollama pull <modelo>`.
```

Los modelos se preguntan en el paso 2. No los descargues desde el contenedor: no hay `ollama` dentro.

## Según el stack

- **Java con LangChain4j:** `references/stacks/langchain4j.md`.
- **Python:** el cliente oficial `ollama` (`uv add ollama`) lee `OLLAMA_HOST`, no `OLLAMA_BASE_URL`. Pasa la URL explícitamente (`ollama.Client(host=os.environ["OLLAMA_BASE_URL"])`) o añade también `OLLAMA_HOST` con el mismo valor en el compose. Con LangChain, `langchain-ollama` y `base_url`.
- **Node:** el cliente oficial `ollama` (`npm install ollama`) con `new Ollama({ host: process.env.OLLAMA_BASE_URL })`.

Comprueba en su documentación el nombre del paquete y la forma de pasar la URL antes de escribirlo en AGENTS.md: cambian entre versiones.
