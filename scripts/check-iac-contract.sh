#!/usr/bin/env bash
# Verifica que todos los módulos *-container-service implementan el contrato común:
#   1. contract.variables.tf idéntico a infra/modules/contract.variables.tf
#   2. exponen las salidas obligatorias.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
contract="$root/infra/modules/contract.variables.tf"
required_outputs=(service_url log_query_hint alerting_target)
status=0

for module in "$root"/infra/modules/*-container-service; do
  name="$(basename "$module")"
  if ! diff -q "$contract" "$module/contract.variables.tf" >/dev/null; then
    echo "✗ $name: contract.variables.tf difiere del contrato común"
    diff -u "$contract" "$module/contract.variables.tf" || true
    status=1
  fi
  for output in "${required_outputs[@]}"; do
    if ! grep -Eq "^output \"$output\"" "$module"/outputs.tf; then
      echo "✗ $name: falta output \"$output\""
      status=1
    fi
  done
  [[ $status -eq 0 ]] && echo "✓ $name cumple el contrato"
done

exit $status
