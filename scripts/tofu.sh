#!/usr/bin/env bash
# Wrapper único para operar los stacks igual en local y en CI.
#   scripts/tofu.sh <aws|azure> <env> <plan|apply|output|destroy> [args extra]
# El backend se toma de infra/stacks/<cloud>/envs/<env>.<backend>.hcl y puede
# sobrescribirse con variables de entorno (lo que hace el CI con las GitHub Variables).
set -euo pipefail

cloud="${1:?cloud requerido: aws|azure}"
env="${2:?entorno requerido: dev|prod}"
action="${3:?acción requerida: plan|apply|output|destroy}"
shift 3

root="$(cd "$(dirname "$0")/.." && pwd)"
dir="$root/infra/stacks/$cloud"
[[ -d "$dir" ]] || { echo "Stack desconocido: $cloud" >&2; exit 2; }
[[ -f "$dir/envs/$env.tfvars" ]] || { echo "Entorno desconocido: $env" >&2; exit 2; }

backend_args=()
case "$cloud" in
  aws)
    backend_args+=("-backend-config=envs/$env.s3.hcl")
    [[ -n "${AWS_STATE_BUCKET:-}" ]] && backend_args+=("-backend-config=bucket=$AWS_STATE_BUCKET")
    [[ -n "${AWS_REGION:-}" ]] && backend_args+=("-backend-config=region=$AWS_REGION")
    ;;
  azure)
    backend_args+=("-backend-config=envs/$env.azurerm.hcl")
    [[ -n "${AZURE_STATE_RESOURCE_GROUP:-}" ]] && backend_args+=("-backend-config=resource_group_name=$AZURE_STATE_RESOURCE_GROUP")
    [[ -n "${AZURE_STATE_STORAGE_ACCOUNT:-}" ]] && backend_args+=("-backend-config=storage_account_name=$AZURE_STATE_STORAGE_ACCOUNT")
    ;;
esac

tf() { tofu -chdir="$dir" "$@"; }

tf init -input=false -reconfigure "${backend_args[@]}" >/dev/null

case "$action" in
  plan)    tf plan -input=false -var-file="envs/$env.tfvars" -out=tfplan "$@" ;;
  apply)   tf apply -input=false "$@" tfplan ;;
  output)  tf output "$@" ;;
  destroy) tf destroy -input=false -var-file="envs/$env.tfvars" "$@" ;;
  *) echo "Acción desconocida: $action" >&2; exit 2 ;;
esac
