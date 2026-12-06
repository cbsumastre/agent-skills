#!/usr/bin/env bash
# Protege la rama principal en GitHub con un ruleset: nadie cambia main sin mi aprobación. También
# activa el aviso privado de vulnerabilidades que indica SECURITY.md.
#
#   bash scripts/proteger-main.sh
#
# Se ejecuta una vez, al hacer público el repo, y se puede repetir: si el ruleset ya existe, lo
# actualiza. En el plan gratuito de GitHub los rulesets solo funcionan en repos públicos, así que
# con el repo privado no hace nada.
#
# Necesita gh con sesión iniciada (gh auth login) como administrador del repo. Bash portable: el
# filtrado JSON lo hace gh con --jq, sin depender de jq.

set -eu
cd "$(dirname "$0")/.."

NOMBRE="proteger-main"

repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
if [ "$(gh repo view --json visibility --jq .visibility)" != PUBLIC ]; then
  echo "$repo no es público: no se protege main todavía (vuelve a ejecutarlo al hacerlo público)."
  exit 0
fi

# Qué hace cada regla:
# - bypass_actors: el rol admin del repo (actor_id 5, es decir, yo) puede saltarse las reglas y
#   seguir haciendo push directo a main. Sin esto me bloquearía a mí mismo, porque GitHub no deja
#   aprobar tus propios pull requests. El id 5 del rol admin no está en la documentación de la API,
#   pero es el que usa GitHub en todos los repos (lo confirman su API y el provider de Terraform).
# - deletion y non_fast_forward: nadie puede borrar main ni reescribir su historial (force push).
# - pull_request: todo cambio entra por pull request con 1 aprobación, que además tiene que ser
#   del code owner (.github/CODEOWNERS, es decir, mía). require_last_push_approval obliga a aprobar
#   de nuevo si el autor sube commits después de la aprobación, y dismiss_stale_reviews_on_push
#   descarta las aprobaciones antiguas, para que no se cuele nada que no haya visto.
# - required_status_checks: los jobs "validar" y "devcontainer" (una comprobación por combinación de
#   la matriz) del workflow publicar.yml tienen que pasar antes del merge. Si cambias la matriz,
#   actualiza la lista.
cuerpo=$(cat <<'JSON'
{
  "name": "proteger-main",
  "target": "branch",
  "enforcement": "active",
  "bypass_actors": [
    { "actor_id": 5, "actor_type": "RepositoryRole", "bypass_mode": "always" }
  ],
  "conditions": {
    "ref_name": { "include": ["~DEFAULT_BRANCH"], "exclude": [] }
  },
  "rules": [
    { "type": "deletion" },
    { "type": "non_fast_forward" },
    {
      "type": "pull_request",
      "parameters": {
        "required_approving_review_count": 1,
        "require_code_owner_review": true,
        "require_last_push_approval": true,
        "dismiss_stale_reviews_on_push": true,
        "required_review_thread_resolution": true
      }
    },
    {
      "type": "required_status_checks",
      "parameters": {
        "strict_required_status_checks_policy": false,
        "required_status_checks": [
          { "context": "validar" },
          { "context": "devcontainer (base)" },
          { "context": "devcontainer (servicios)" },
          { "context": "devcontainer (java)" }
        ]
      }
    }
  ]
}
JSON
)

id=$(gh api "repos/$repo/rulesets" --jq ".[] | select(.name == \"$NOMBRE\") | .id")
if [ -n "$id" ]; then
  echo "$cuerpo" | gh api -X PUT "repos/$repo/rulesets/$id" --input - >/dev/null
  echo "Ruleset $NOMBRE actualizado en $repo."
else
  echo "$cuerpo" | gh api -X POST "repos/$repo/rulesets" --input - >/dev/null
  echo "Ruleset $NOMBRE creado en $repo."
fi
echo "Revísalo en https://github.com/$repo/settings/rules"

# Activa el aviso privado de vulnerabilidades (pestaña Security → Report a vulnerability), que es el
# canal que indican SECURITY.md y la plantilla de issues. Es idempotente: activarlo dos veces no
# falla.
gh api -X PUT "repos/$repo/private-vulnerability-reporting" >/dev/null
echo "Aviso privado de vulnerabilidades activado en $repo."
