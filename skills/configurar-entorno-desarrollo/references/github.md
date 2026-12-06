# Preparar el repositorio para publicarlo en GitHub

Para cuando el usuario va a crear el repositorio en GitHub, hacerlo público o prepararlo antes de compartirlo ("prepara el repo para GitHub", "protege main", "configura los secrets del repo", "voy a hacer público el repo"). Es un modo propio: no necesita devcontainer ni regenera nada del entorno.

El objetivo es **asesorar**: explicar qué conviene configurar y por qué, y aplicar solo lo que el usuario acepte. Casi todo son cambios en un servicio externo, visibles para otras personas y a veces difíciles de deshacer, así que nada se ejecuta sin su confirmación explícita.

## Reglas

- **Ni commits ni push.** Los hace siempre el usuario, como dice AGENTS.md. Tampoco crees el remoto con `gh repo create --push`: si no existe, dale el comando para que lo ejecute él, o créalo sin `--push` si te lo pide.
- **Enseña cada comando antes de ejecutarlo**, sobre todo los `gh api` con `-X PUT`, `PATCH` o `POST`.
- **Disponibilidad según plan y visibilidad.** Muchas funciones dependen del plan de GitHub (Free, Pro, Team…) y de si el repo es público o privado: por ejemplo, en el plan Free los rulesets, la protección de ramas y los environments con reglas solo funcionan en repos públicos, y secret scanning en repos privados es de pago. Esto cambia: **compruébalo en la documentación de GitHub** ([planes](https://docs.github.com/en/get-started/learning-about-github/githubs-plans) y la página de cada función) antes de proponer algo, y no ofrezcas lo que su plan no permite, o dilo.
- **Los secretos no pasan por el chat.** Para guardar un secret, el usuario ejecuta `gh secret set NOMBRE` y pega el valor en el prompt. No le pidas el valor ni lo escribas en un comando.

## 1. Situación (solo lectura)

- `gh auth status`: si no hay sesión, pide al usuario que ejecute `gh auth login` y espera.
- `git remote -v` y, si hay remoto en GitHub, `gh repo view --json nameWithOwner,visibility,owner,defaultBranchRef`: si existe, si es público o privado y si es de una cuenta personal o de una organización.
- `ls .github` y la raíz: workflows, `CODEOWNERS`, `dependabot.yml`, `LICENSE`, `SECURITY.md`…
- Los nombres de los jobs de los workflows (`.github/workflows/*.yml`), para los checks requeridos del ruleset.

## 2. Una sola pregunta

En un único mensaje, la checklist numerada, cada punto con su porqué en una línea y marcando los que no aplican (por el plan, la visibilidad o porque ya están). Por defecto, propón todos los que apliquen. El usuario responde con números o "todos".

### Antes del primer push o de hacerlo público

1. **Secretos en el código y en el historial.** Al publicar, cualquiera ve todo el historial, no solo el último commit. Revisa que `.gitignore` cubra `.env` y similares y busca secretos con `git grep` en el árbol y `git log -p` (claves `sk-`, `ghp_`, `AKIA`, `-----BEGIN`, `password=`…). Si aparece alguno, dile que lo revoque y lo rote: borrarlo con un commit nuevo no lo saca del historial.
2. **Licencia**, si va a ser público: sin `LICENSE`, nadie tiene permiso legal para usar el código. Pregunta cuál (MIT por defecto).

### Proteger la rama principal

3. **Ruleset en `main`.** Evita que se borre la rama, que se reescriba su historial (force push) y que entren cambios sin pull request. Proponlo así:
   - reglas `deletion` y `non_fast_forward`;
   - `pull_request` con 1 aprobación (y `require_code_owner_review` si hay `CODEOWNERS`);
   - `required_status_checks` con los jobs de CI que existan (sin CI, omítelo);
   - `bypass_actors` con el rol de administrador (`{"actor_id": 5, "actor_type": "RepositoryRole", "bypass_mode": "always"}`), porque GitHub no deja aprobar tus propios pull requests y, si el usuario trabaja solo, se bloquearía a sí mismo. Explícale que con el bypass puede seguir haciendo push directo.

   Se crea con `gh api -X POST repos/<owner>/<repo>/rulesets --input -` y un JSON con `"target": "branch"`, `"enforcement": "active"` y `"conditions": {"ref_name": {"include": ["~DEFAULT_BRANCH"], "exclude": []}}`. Si ya existe uno con ese nombre (`gh api repos/<owner>/<repo>/rulesets`), se actualiza con `-X PUT .../rulesets/<id>`. Comprueba los campos en la [API de rulesets](https://docs.github.com/en/rest/repos/rules). Si el usuario quiere repetirlo más adelante, ofrécele guardarlo como script en `scripts/`.
4. **`CODEOWNERS`** (`.github/CODEOWNERS`, por ejemplo `* @<usuario>`): asigna quién revisa cada parte y, con el punto 3, hace obligatoria su aprobación.

### Secrets y variables de GitHub Actions

5. **Secrets fuera del repo.** Lo que necesiten los workflows (tokens de despliegue, claves de API) va en secrets de GitHub, nunca en el código, el compose ni el `.env` versionado:
   - `gh secret set NOMBRE`: el usuario pega el valor en el prompt;
   - `gh secret set -f .env.produccion`: carga varios desde un archivo dotenv que no esté versionado;
   - `gh secret set NOMBRE --env produccion`: secret de un environment, solo visible para los jobs que lo usen;
   - `gh secret set NOMBRE --app dependabot`: si Dependabot necesita acceder a un registro privado;
   - `gh variable set NOMBRE --body "<valor>"`: para valores que no son secretos (URLs, nombres de región).

   Lista los secrets que usan los workflows (`secrets.<NOMBRE>` en `.github/workflows/`) y comprueba con `gh secret list` cuáles faltan.
6. **Environments** (`produccion`, `staging`) para los despliegues, con revisores obligatorios si su plan lo permite: así un despliegue a producción espera la aprobación del usuario.
7. **Workflows con permisos mínimos:** `permissions:` explícito en cada workflow o job (por ejemplo `contents: read`), para que un paso comprometido no pueda escribir en el repo. Si no los tienen, propón añadirlos.

### Seguridad

8. **Avisos de Dependabot** y actualizaciones automáticas de seguridad: avisan de dependencias vulnerables y abren pull requests con la corrección.
   - `gh api -X PUT repos/<owner>/<repo>/vulnerability-alerts`
   - `gh api -X PUT repos/<owner>/<repo>/automated-security-fixes`
9. **`.github/dependabot.yml`** para mantener al día las dependencias del stack (npm, maven, pip, gomod…) y las acciones de los workflows (`github-actions`), con una frecuencia semanal para no saturar. Comprueba los valores de `package-ecosystem` en la [documentación de Dependabot](https://docs.github.com/en/code-security/dependabot/working-with-dependabot/dependabot-options-reference).
10. **Secret scanning y push protection:** detectan secretos en el repo y bloquean el push que los contenga. Si su plan lo permite (en repos públicos suele estar disponible):
    `gh api -X PATCH repos/<owner>/<repo> --input -` con `{"security_and_analysis": {"secret_scanning": {"status": "enabled"}, "secret_scanning_push_protection": {"status": "enabled"}}}`.
11. **Aviso privado de vulnerabilidades**, si es público: permite que alguien reporte un fallo de seguridad sin publicarlo en un issue. `gh api -X PUT repos/<owner>/<repo>/private-vulnerability-reporting`.

### Si va a ser público

12. **Archivos de comunidad**, para que la gente sepa qué puede hacer y cómo participar:
    - `SECURITY.md`: cómo reportar vulnerabilidades (el canal del punto 11);
    - `CONTRIBUTING.md`: si acepta issues y pull requests y cómo prepararlos;
    - `CODE_OF_CONDUCT.md`: por ejemplo, el [Contributor Covenant](https://www.contributor-covenant.org/), que tiene traducción oficial al español (descárgala, no la escribas de memoria);
    - plantillas de issues y pull requests en `.github/`.

    Pregunta qué política de contribuciones quiere y por qué vía privada quiere recibir los avisos. No pongas su email sin que lo diga.
13. **Descripción y temas del repo** (`gh repo edit --description "<…>" --add-topic <tema>`), para que se encuentre.

## 3. Aplicar

- Primero los archivos del repo (puntos 1, 2, 4, 7, 9 y 12): créalos o edítalos y dile que los revise y los suba él con su commit.
- Después, la configuración en GitHub (puntos 3, 5, 6, 8, 10, 11 y 13), una por una y enseñando cada comando. Si el remoto aún no existe, o si algo depende de que sea público, déjalos para después del push o del cambio de visibilidad y dale los comandos.
- Si un comando falla porque su plan no lo permite, explícalo en una línea y sigue con el resto.

## 4. Resumen

- Qué se ha configurado en GitHub y qué archivos se han creado o cambiado.
- Qué ha quedado pendiente y por qué (plan, visibilidad, falta el push), con los comandos para hacerlo después.
- Los secrets que faltan por cargar, con su `gh secret set`.
