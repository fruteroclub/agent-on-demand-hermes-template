#!/usr/bin/env bash
set -euo pipefail
set +x

cd "$(dirname "${BASH_SOURCE[0]}")/.."

IMAGE_NAME="${IMAGE_NAME:-agent-on-demand-hermes:local}"
MODE="${1:-}"
SESSION_NAME="${SESSION_NAME:-hermes-check}"
RUN_DOCTOR=0

if [ "$MODE" = "--real-key" ]; then
  if [ -z "${NEBIUS_API_KEY:-}" ]; then
    printf '%s\n' "FAIL: NEBIUS_API_KEY is required for --real-key"
    exit 1
  fi
  KEY="$NEBIUS_API_KEY"
elif [ "$MODE" = "--doctor" ]; then
  KEY="dummy-local-validation-key"
  RUN_DOCTOR=1
else
  KEY="dummy-local-validation-key"
fi

node scripts/local-tenki.mjs terminate --session "$SESSION_NAME" >/dev/null 2>&1 || true

cleanup() {
  node scripts/local-tenki.mjs terminate --session "$SESSION_NAME" >/dev/null 2>&1 || true
}
trap cleanup EXIT

node scripts/local-tenki.mjs create \
  --name "$SESSION_NAME" \
  --image "$IMAGE_NAME" \
  --env "NEBIUS_API_KEY=$KEY" \
  --env "AOD_RUN_HERMES_DOCTOR=$RUN_DOCTOR"

node scripts/local-tenki.mjs exec \
  --session "$SESSION_NAME" \
  --shell \
  -- 'agent-on-demand-setup && agent-on-demand-check && hermes --version'
