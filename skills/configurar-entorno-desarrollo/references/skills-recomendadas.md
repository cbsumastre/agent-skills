# Skills extra para el proyecto

En el paso 2 se proponen skills de terceros que encajen con el stack. Se instalan en el proyecto, no en el usuario, para que viajen con el repo.

## Catálogo recomendado

Comprobado el 2026-11-12: el repo existe y el `SKILL.md` está ahí. **El valor de `-s` es el `name` del frontmatter, que no siempre coincide con la carpeta.**

| Categoría | Repo | `-s` (name) | Para qué | Proponer cuando |
| --- | --- | --- | --- | --- |
| Diseño | `anthropics/skills` | `frontend-design` | Interfaces con diseño cuidado, lejos del aspecto genérico | Cualquier frontend web |
| Diseño | `vercel-labs/agent-skills` | `web-design-guidelines` | Revisa la UI: accesibilidad, rendimiento y UX | Cualquier frontend web |
| Diseño | `anthropics/skills` | `theme-factory` | Temas de color y tipografía coherentes | Si pide trabajo visual o de marca |
| Frontend | `vercel-labs/agent-skills` | `vercel-react-best-practices` | Reglas de rendimiento de React y Next.js | React, Next.js |
| Frontend | `vercel-labs/agent-skills` | `vercel-composition-patterns` | Componentes compuestos en lugar de muchos props booleanos | React, Next.js |
| Frontend | `vercel-labs/agent-skills` | `vercel-react-native-skills` | Rendimiento, layout y animación en React Native | Expo |
| Frontend | `shadcn-ui/ui` | `shadcn` | Componentes de shadcn/ui | React o Next.js con shadcn |
| Testing | `anthropics/skills` | `webapp-testing` | Probar apps web en el navegador con Playwright | Frontend web, sobre todo con el MCP de Playwright |
| Testing | `obra/superpowers` | `test-driven-development` | TDD: test primero, luego código | Cualquier stack, si lo quiere |
| Depuración | `obra/superpowers` | `systematic-debugging` | Depurar por hipótesis en vez de a ciegas | Cualquier stack |
| Calidad | `obra/superpowers` | `verification-before-completion` | Comprobar antes de dar algo por terminado | Cualquier stack |
| Base de datos | `supabase/agent-skills` | `supabase-postgres-best-practices` | Buenas prácticas de Postgres (índices, consultas, esquema) | Si hay Postgres |

Para Vue, Java y Python, ofrece la búsqueda en vivo.

Por defecto, propone los de diseño y frontend que encajen con el stack, más `systematic-debugging`. El resto, solo si los pide o encajan claramente.

## Skills que elige el usuario

Pregunta siempre si quiere alguno que ya conozca, aunque no esté en el catálogo: `owner/repo` con skills concretos, `owner/repo` entero o una URL de GitHub.

Compruébalo antes como en la búsqueda en vivo. Para ver los skills de un repo y su `name` (el valor de `-s`): `npx -y skills add <owner/repo> --list`.

## Búsqueda en vivo

Si el usuario quiere buscar más, o el stack no tiene entradas en el catálogo:

```bash
npx -y skills find <palabra clave>          # p. ej. vue, spring, fastapi, tailwind
npx -y skills find <palabra> --owner <org>  # solo en los repos de una organización
```

También en <https://skills.sh>, ordenado por instalaciones. Antes de proponer uno, comprueba que el repo existe y lee su `SKILL.md`: da instrucciones al agente, así que hay que saber qué dice. Prefiere organizaciones conocidas o con muchas instalaciones, y di de dónde sale cada uno.

## Instalación

Se instalan dentro del contenedor, porque `npx skills` pide Node 22.20 o superior y el anfitrión puede no tenerlo. El paquete `skills` va con versión fijada (clave `skills` de `versiones.sh`).

**Qué se versiona.** `skills-lock.json` sí: registra el origen y el hash de cada skill. Las carpetas de los skills de terceros no: se restauran desde el lock al crear el contenedor, como `node_modules` desde `package-lock.json`. Así el repo no arrastra código ajeno y cada creación deja exactamente lo del lock, sin actualizar nada.

En `post-create.sh`, en `{{PASOS_SKILLS}}`:

```bash
echo "==> Skills del proyecto"
if [ -f skills-lock.json ]; then
  # Restaura exactamente lo que dice el lock (versionado). No actualiza nada: para eso, el modo ajuste.
  npx -y skills@{{VERSION_SKILLS}} experimental_install --frozen-lockfile -a {{AGENTES_SKILLS}} || true
else
  # Primera vez: instala los elegidos y crea skills-lock.json, que hay que versionar.
  npx -y skills@{{VERSION_SKILLS}} add <owner/repo> -s <name> [<name>…] -a {{AGENTES_SKILLS}} -y || true
fi
```

Una línea `add` por repo, con todos sus skills elegidos. Tras la primera creación ya no se ejecutan, pero se dejan como referencia del origen de cada skill.

Sustituye `{{AGENTES_SKILLS}}` por los IDs de los agentes elegidos, separados por espacios:

| Agente | ID para `-a` | Dónde lo instala (proyecto) |
| --- | --- | --- |
| Claude Code | `claude-code` | `.claude/skills/` |
| opencode | `opencode` | `.agents/skills/` |
| Codex | `codex` | `.agents/skills/` |
| Antigravity CLI | `antigravity-cli` | `.agents/skills/` |
| GitHub Copilot CLI | `github-copilot` | `.agents/skills/` |

**`.gitignore`:** una línea por skill de terceros y por carpeta donde se instale:

```gitignore
# Skills de terceros: se restauran desde skills-lock.json al crear el contenedor
.agents/skills/frontend-design/
.claude/skills/frontend-design
```

No se ignoran las carpetas enteras porque en ellas también pueden vivir skills propios del proyecto, que sí se versionan. La entrada de `.claude/skills/` va sin `/` final porque `npx skills` puede crearla como enlace simbólico, y un patrón con `/` no coincide con un enlace.

**Actualizar** es una acción explícita, no algo que pase al crear el contenedor: desde el modo ajuste, `npx -y skills@<versión> update -p -y` dentro del contenedor, y se versiona el `skills-lock.json` modificado.

En el resumen final, indica qué skills se instalan, de dónde salen y que hay que versionar `skills-lock.json` tras la primera creación del contenedor.
