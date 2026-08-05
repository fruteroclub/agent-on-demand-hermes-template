#!/usr/bin/env bash
set -euo pipefail
set +x

if [ -z "${NEBIUS_API_KEY:-}" ]; then
  printf '%s\n' "FAIL: NEBIUS_API_KEY is not loaded."
  printf '%s\n' "Run: read -rs NEBIUS_API_KEY && export NEBIUS_API_KEY"
  exit 1
fi

HERMES_HOME="${HERMES_HOME:-$HOME/.hermes}"
HERMES_BACKING_MODEL="${HERMES_BACKING_MODEL:-Qwen/Qwen3-235B-A22B-Instruct-2507}"
TS="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$HOME/.config/agent-on-demand/backups/$TS"

install -d -m 700 "$HERMES_HOME" "$BACKUP_DIR"

backup_if_present() {
  local src="$1"
  local name="$2"
  if [ -f "$src" ]; then
    cp "$src" "$BACKUP_DIR/$name"
  fi
}

backup_if_present "$HERMES_HOME/config.yaml" "hermes-config.yaml"
backup_if_present "$HERMES_HOME/.env" "hermes-env"

cat > "$HERMES_HOME/.env" <<EOF
NEBIUS_API_KEY=$NEBIUS_API_KEY
EOF
chmod 600 "$HERMES_HOME/.env"

cat > "$HERMES_HOME/config.yaml" <<YAML
custom_providers:
  - name: nebius-token-factory
    base_url: https://api.tokenfactory.nebius.com/v1/
    key_env: NEBIUS_API_KEY
    api_mode: chat_completions
    models:
      NousResearch/Hermes-4-70B:
        context_length: 131072
      Qwen/Qwen3-235B-A22B-Instruct-2507:
        context_length: 262144
      nvidia/NVIDIA-Nemotron-3-Nano-30B-A3B:
        context_length: 262144
      deepseek-ai/DeepSeek-V4-Pro:
        context_length: 1048576

model:
  provider: custom:nebius-token-factory
  default: $HERMES_BACKING_MODEL

model_aliases:
  nebius-qwen:
    provider: custom:nebius-token-factory
    model: Qwen/Qwen3-235B-A22B-Instruct-2507
  nebius-hermes-model:
    provider: custom:nebius-token-factory
    model: NousResearch/Hermes-4-70B
  nebius-cheap:
    provider: custom:nebius-token-factory
    model: nvidia/NVIDIA-Nemotron-3-Nano-30B-A3B
  nebius-big:
    provider: custom:nebius-token-factory
    model: deepseek-ai/DeepSeek-V4-Pro
YAML
chmod 600 "$HERMES_HOME/config.yaml"

printf '%s\n' "OK: configured Hermes Agent for Nebius Token Factory"
printf 'backing_model=%s\n' "$HERMES_BACKING_MODEL"
printf 'backup_dir=%s\n' "$BACKUP_DIR"
printf '%s\n' "Next: agent-on-demand-check"
