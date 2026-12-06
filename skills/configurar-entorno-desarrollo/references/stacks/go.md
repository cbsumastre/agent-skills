# Go

APIs, CLIs y herramientas que se distribuyen como un solo binario.

## devcontainer

- Features (antes de node en `features` y en `overrideFeatureInstallOrder`). La versión es la clave `go` de `versiones.sh`:

  ```jsonc
  "ghcr.io/devcontainers/features/go:1": {
    "version": "{{VERSION_GO}}"
  },
  ```

  Y en el orden: `"ghcr.io/devcontainers/features/go"` entre common-utils y node.
- Extensiones: `golang.go`.
- post-create: `[ -f go.mod ] && go mod download || true`.

## Generar la aplicación (dentro del contenedor)

```bash
go mod init <ruta del módulo>   # p. ej. github.com/<usuario>/{{NOMBRE}}
```

Crea solo `go.mod`, así que no choca con los archivos existentes.

## PWA

Si sirve una web, la PWA es del frontend. Si el propio Go sirve HTML, aplica la idea general: manifest, service worker y prueba offline con el binario de producción.

## AGENTS.md

- **Comandos:** `go run .`, `go test ./...`, `go build ./...`, `go vet ./...` y `gofmt -l .`.
- **Convenciones:** paquetes pequeños; errores devueltos y envueltos con `%w`, nunca ignorados; nada de `panic` en código de librería.

## Permisos en .claude/settings.json

`"Bash(go run *)"`, `"Bash(go test *)"`, `"Bash(go build *)"`, `"Bash(go vet *)"`, `"Bash(gofmt *)"`.

## .gitignore

La base común más el binario generado (`/{{NOMBRE}}`) y `/bin/`.
