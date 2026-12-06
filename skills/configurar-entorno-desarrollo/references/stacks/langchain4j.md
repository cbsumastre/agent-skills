# LangChain4j (con Spring Boot o Quarkus)

IA en Java. Se combina con `spring-boot.md` o `quarkus.md`. Si usa Ollama, lee también `references/ollama.md`.

Datos comprobados en la documentación oficial (docs.langchain4j.dev y docs.quarkiverse.io/quarkus-langchain4j) el 2026-11-12. Las versiones no se escriben de memoria: consulta la última en Maven Central al añadir las dependencias.

## Spring Boot

**Dependencias** (groupId `dev.langchain4j`). Los starters siguen el patrón `langchain4j-<integración>-spring-boot-starter` para Spring Boot 3 y `langchain4j-<integración>-spring-boot4-starter` para Spring Boot 4. Mira la versión de Spring Boot del `pom.xml` generado y elige el sufijo que corresponda:

- `langchain4j-spring-boot-starter` (o `…-spring-boot4-starter`): AI Services declarativos con `@AiService`;
- el del proveedor: `langchain4j-ollama-…` o `langchain4j-open-ai-…`.

**Configuración** en `application.properties`:

```properties
# Ollama en el anfitrión (references/ollama.md)
langchain4j.ollama.chat-model.base-url=${OLLAMA_BASE_URL}
langchain4j.ollama.chat-model.model-name=<modelo>

# OpenAI: la clave llega del anfitrión por el compose (OPENAI_API_KEY: ${OPENAI_API_KEY:-})
langchain4j.open-ai.chat-model.api-key=${OPENAI_API_KEY}
langchain4j.open-ai.chat-model.model-name=<modelo>
```

Para respuestas en streaming, el prefijo es `streaming-chat-model` en lugar de `chat-model`. Para depurar, `…chat-model.log-requests=true` y `log-responses=true`.

**AI Service:**

```java
@AiService
interface Assistant {

    @SystemMessage("Eres un asistente amable")
    String chat(String userMessage);
}
```

Se inyecta como cualquier bean (por constructor).

## Quarkus

**Dependencias:** la extensión del proveedor de Quarkiverse, `io.quarkiverse.langchain4j:quarkus-langchain4j-ollama` (o `…-openai`). Con `quarkus-langchain4j-bom` en `dependencyManagement`, la versión la gestiona el BOM y basta con el artefacto. Al generar con el plugin de Maven, añádela a `-Dextensions`.

**Configuración** en `application.properties`:

```properties
quarkus.langchain4j.ollama.base-url=${OLLAMA_BASE_URL}
quarkus.langchain4j.ollama.chat-model.model-id=<modelo>
# Dev Services arranca su propio Ollama en un contenedor si no encuentra uno, y necesita Docker
# dentro del contenedor (que no hay por defecto). Ollama ya corre en el anfitrión:
quarkus.langchain4j.ollama.devservices.enabled=false
```

**AI Service:** interfaz anotada con `@RegisterAiService`, inyectable con CDI. Comprueba la forma exacta en la página de AI Services de la documentación de Quarkus LangChain4j.

## Tests

- Los tests unitarios no deben llamar al modelo: son lentos, cuestan dinero (en proveedores de pago) y no son deterministas. Sustituye el AI Service por un doble (`@MockitoBean` en Spring Boot, `@InjectMock` en Quarkus) o usa un `ChatModel` falso.
- Las pruebas contra el modelo real, aparte (un perfil o una etiqueta de JUnit), y solo cuando se pidan.

## AGENTS.md

- **Entorno:** el proveedor (Ollama en el anfitrión con sus modelos, u OpenAI con la clave en `OPENAI_API_KEY` del anfitrión).
- **Convenciones:**
  - servicios de IA declarativos (AI Services), no llamadas sueltas al modelo repartidas por el código;
  - prompts en anotaciones (`@SystemMessage`, `@UserMessage`) o en recursos, no concatenando cadenas;
  - la configuración del modelo en `application.properties`, nunca en el código;
  - los tests no llaman al modelo real (ver arriba).
