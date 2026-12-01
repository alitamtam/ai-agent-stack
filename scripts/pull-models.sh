#!/usr/bin/env bash
# Pull every Ollama model referenced by the active LiteLLM config.
# Usage: scripts/pull-models.sh [--list]
set -euo pipefail
cd "$(dirname "$0")/.."

config="${LITELLM_CONFIG:-}"
if [[ -z "$config" && -f .env ]]; then
  config="$(sed -n 's/^LITELLM_CONFIG=//p' .env | tail -n 1)"
fi
config="litellm/${config:-config.yaml}"

[[ -f "$config" ]] || { echo "Config not found: $config" >&2; exit 1; }

models="$(sed -nE 's#^[[:space:]]*model:[[:space:]]*ollama(_chat)?/([^[:space:]]+).*#\2#p' "$config" | sort -u)"
[[ -n "$models" ]] || { echo "No Ollama models in $config" >&2; exit 1; }

if [[ "${1:-}" == "--list" ]]; then
  echo "$models"
  exit 0
fi

for model in $models; do
  echo "==> $model"
  docker compose exec -T ollama ollama pull "$model" < /dev/null
done
