#!/usr/bin/env bash
# Smoke test contra un entorno desplegado: readiness + flujo de negocio mínimo.
#   scripts/smoke-test.sh https://servicio.example.com
set -euo pipefail
base="${1:?URL base requerida}"
retries="${SMOKE_RETRIES:-30}"

for i in $(seq 1 "$retries"); do
  if curl -fsS --max-time 5 "$base/health/ready" >/dev/null; then break; fi
  [[ $i -eq $retries ]] && { echo "✗ readiness no respondió tras $retries intentos" >&2; exit 1; }
  sleep 10
done
echo "✓ readiness OK"

id="$(curl -fsS --max-time 5 -X POST "$base/v1/tasks" -H 'content-type: application/json' -d '{"title":"smoke-test"}' \
  | sed -E 's/.*"id":"([^"]+)".*/\1/')"
curl -fsS --max-time 5 "$base/v1/tasks/$id" >/dev/null
echo "✓ flujo crear/consultar OK ($id)"
