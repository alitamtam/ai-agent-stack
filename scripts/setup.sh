#!/usr/bin/env bash
# Create .env from .env.example with random secrets. Never overwrites .env.
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ -e .env ]]; then
  echo ".env already exists, leaving it untouched."
  exit 0
fi

command -v openssl >/dev/null || { echo "openssl is required" >&2; exit 1; }

litellm_key="sk-$(openssl rand -hex 32)"
webui_key="$(openssl rand -hex 32)"

umask 077
sed -e "s|^LITELLM_MASTER_KEY=.*|LITELLM_MASTER_KEY=${litellm_key}|" \
    -e "s|^WEBUI_SECRET_KEY=.*|WEBUI_SECRET_KEY=${webui_key}|" \
    .env.example > .env

echo "Created .env with random secrets."
